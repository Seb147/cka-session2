# W35: Sauvegarde d'etcd — Exercices

## Tâche 1 — Créer des workloads de test
Créez 4 deployments avec 4 images différentes et des nombres de réplicas différents dans le namespace `test-backup` :

```bash
kubectl create namespace test-backup
kubectl create deployment app1 --image=nginx:latest --replicas=2 -n test-backup
kubectl create deployment app2 --image=redis:alpine --replicas=3 -n test-backup
kubectl create deployment app3 --image=python:3.9 --replicas=4 -n test-backup
kubectl create deployment app4 --image=busybox --replicas=1 -n test-backup -- sleep 3600
```

## Tâche 2 — Réaliser un snapshot d'etcd
Effectuez une sauvegarde (snapshot) dans un répertoire nommé `snapshots` créé à la racine (`/`) :

```bash
mkdir /snapshots
ETCDCTL_API=3 etcdctl snapshot save /snapshots/etcd-snapshot.db \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key
```
Vérifiez le snapshot : `etcdctl snapshot status /snapshots/etcd-snapshot.db -w table`

## Tâche 3 — Casser l'état du cluster
Supprimez tous les deployments du namespace `test-backup` :

```bash
kubectl delete deployments -n test-backup --all
```

## Tâche 4 — Restaurer à partir du snapshot

⚠️ **Ne restaurez jamais dans le répertoire de données d'etcd pendant qu'il tourne**, et n'arrêtez pas seulement kubelet : kubelet ne tue pas les conteneurs déjà en cours d'exécution, etcd continuerait à tourner et à réécrire son répertoire de données.

Arrêtez proprement etcd et kube-apiserver en sortant leurs manifests du répertoire des static pods :

```bash
mv /etc/kubernetes/manifests/etcd.yaml /root/etcd.yaml.bak
mv /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.bak
```

Restaurez le snapshot **directement dans le répertoire de données déjà utilisé par etcd** (`/var/lib/etcd`, celui référencé par le manifest `etcd.yaml`). À partir d'etcd v3.5, la commande recommandée est `etcdutl snapshot restore` :

```bash
etcdutl snapshot restore /snapshots/etcd-snapshot.db --data-dir=/var/lib/etcd
```

Remettez les manifests en place, attendez le redémarrage des static pods puis vérifiez :

```bash
mv /root/etcd.yaml.bak /etc/kubernetes/manifests/etcd.yaml
mv /root/kube-apiserver.yaml.bak /etc/kubernetes/manifests/kube-apiserver.yaml
kubectl get deployments -n test-backup   # app1..app4 sont de retour
```

⚠️ Si vous restaurez vers un autre répertoire (ex. `--data-dir=/var/lib/etcd-restore`), vous devez aussi modifier le **volume `hostPath`** du manifest `etcd.yaml` (monté sur `/var/lib/etcd`), pas seulement le flag `--data-dir`. Sinon le conteneur voit un répertoire vide et démarre un cluster etcd vide : namespaces, nodes, workloads… tout disparaît.
