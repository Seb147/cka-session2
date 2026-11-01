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
Restaurez l'état du cluster à partir du snapshot dans `/snapshots` :

```bash
ETCDCTL_API=3 etcdctl snapshot restore /snapshots/etcd-snapshot.db \
  --data-dir=/var/lib/etcd-restore
```
Faites pointer le manifest d'etcd (`/etc/kubernetes/manifests/etcd.yaml`) vers le répertoire de données restauré (`--data-dir=/var/lib/etcd-restore`), puis vérifiez :

```bash
kubectl get deployments -n test-backup   # app1..app4 sont de retour
```
