# W35: Sauvegarde d'etcd — Solutions

> ⚠️ **Environnement** : ce TP nécessite un accès direct à l'etcd (nœud control-plane kubeadm). Sur un cluster **EKS**, l'etcd est géré par AWS et inaccessible ; seules les Tâches 1 (workloads de test) et 3 (suppression) sont exécutables — vérifié sur ce cluster. La sauvegarde/restauration sur EKS passe par d'autres mécanismes (snapshots EBS, Velero). Sur **k3s**, l'etcd (sqlite par défaut, ou etcd) est accessible à root sous `/var/lib/rancher/k3s/server/db/` avec les certificats `server/tls/etcd/` — le même principe de snapshot s'applique mais avec d'autres chemins, et nécessite root.

## Tâche 1
```bash
kubectl create namespace test-backup
kubectl create deployment app1 --image=nginx:latest --replicas=2 -n test-backup
kubectl create deployment app2 --image=redis:alpine --replicas=3 -n test-backup
kubectl create deployment app3 --image=python:3.9 --replicas=4 -n test-backup
kubectl create deployment app4 --image=busybox --replicas=1 -n test-backup -- sleep 3600
```

## Tâche 2
Exécutez sur le nœud control-plane (adaptez les chemins pour MicroK8s : certificats sous `/var/snap/microk8s/current/var/kubernetes/backend/`) :

```bash
mkdir -p /snapshots
ETCDCTL_API=3 etcdctl snapshot save /snapshots/etcd-snapshot.db \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key
# Snapshot enregistré : /snapshots/etcd-snapshot.db

ETCDCTL_API=3 etcdctl snapshot status /snapshots/etcd-snapshot.db -w table
```

## Tâche 3
```bash
kubectl delete deployments -n test-backup --all
kubectl get deployments -n test-backup   # Aucune ressource trouvée
```

## Tâche 4
La restauration remplace intégralement le répertoire de données d'etcd : etcd et kube-apiserver doivent être **arrêtés** pendant l'opération. Arrêter kubelet ne suffit pas (les conteneurs déjà lancés continuent de tourner) ; on sort les manifests des static pods, ce qui fait réellement supprimer les pods :

```bash
mv /etc/kubernetes/manifests/etcd.yaml /root/etcd.yaml.bak
mv /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.bak
```

Puis on restaure le snapshot **dans le même répertoire de données que celui du manifest** (`/var/lib/etcd` — vérifiez le flag `--data-dir` et le volume `hostPath` dans `etcd.yaml`). À partir d'etcd v3.5, la commande recommandée (cf. doc etcd « Restoring from a snapshot ») est `etcdutl` :

```bash
etcdutl snapshot restore /snapshots/etcd-snapshot.db --data-dir=/var/lib/etcd
# équivalent ancien : ETCDCTL_API=3 etcdctl snapshot restore ... (déprécié en v3.5, supprimé en v3.6)
```

On remet les manifests en place : le kubelet recrée les static pods etcd et kube-apiserver avec les données restaurées (le restart d'apiserver est nécessaire, le cluster restauré a un nouvel ID de cluster) :

```bash
mv /root/etcd.yaml.bak /etc/kubernetes/manifests/etcd.yaml
mv /root/kube-apiserver.yaml.bak /etc/kubernetes/manifests/kube-apiserver.yaml
kubectl get deployments -n test-backup
# app1..app4 restaurés avec leur nombre de réplicas d'origine
```

### Pourquoi une restauration « réussie » peut vider le cluster
- **Restauration dans un nouveau répertoire sans corriger le volume `hostPath`** : si on restaure vers `/var/lib/etcd-restore` et qu'on ne change que le flag `--data-dir` du manifest, le conteneur etcd n'a pas ce répertoire dans ses montages (le pod kubeadm monte `hostPath: /var/lib/etcd`). etcd crée alors un répertoire vide et démarre un **cluster etcd vide** : tous les namespaces, nodes, etc. « disparaissent », comme si le cluster revenait à son état initial. C'est le symptôme observé.
- **Restauration pendant qu'etcd tourne** : etcd réécrit son répertoire de données (WAL) et écrase la restauration ; l'arrêt de kubelet seul ne stoppe pas les conteneurs déjà en exécution.
- **Pas de redémarrage de kube-apiserver** : le cluster restauré a un nouvel ID, l'apiserver doit redémarrer pour s'y reconnecter (ce que fait la manipulation des static pods).

La règle simple : **restaurer directement dans `/var/lib/etcd`, etcd et apiserver arrêtés, puis remettre les manifests** — aucune modification du manifest n'est nécessaire.
