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
```bash
systemctl stop kubelet    # arrêter le trafic vers l'API server/etcd (ou arrêter MicroK8s)
ETCDCTL_API=3 etcdctl snapshot restore /snapshots/etcd-snapshot.db \
  --data-dir=/var/lib/etcd-restore
```
Mettez à jour `/etc/kubernetes/manifests/etcd.yaml` : remplacez `--data-dir` par `/var/lib/etcd-restore`, attendez le redémarrage du static pod, puis :

```bash
systemctl start kubelet
kubectl get deployments -n test-backup
# app1..app4 restaurés avec leur nombre de réplicas d'origine
```
Une restauration à partir d'un snapshot doit recréer le répertoire de données d'etcd à partir de zéro (`snapshot restore` écrit un nouveau répertoire de données) ; l'API server est hors ligne pendant l'opération.
