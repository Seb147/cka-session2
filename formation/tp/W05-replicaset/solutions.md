# W05 : ReplicaSet — Solutions

## Tâche 1
```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: nginx-rs
spec:
  replicas: 3
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx
```
```bash
kubectl apply -f nginx-rs.yaml
kubectl get rs
```

## Tâche 2
```bash
kubectl scale replicaset nginx-rs --replicas=5
```

## Tâche 3
```bash
kubectl edit replicaset nginx-rs
```
Remplacez `replicas: 5` par `replicas: 2` et sauvegardez. (Équivalent : `kubectl scale rs nginx-rs --replicas=2`.)

## Tâche 4
```bash
kubectl get pods
kubectl delete pod <un-des-noms-de-pods>
```

## Tâche 5
```bash
kubectl get pods
```
Il y a à nouveau **2** Pods. Le contrôleur du ReplicaSet détecte la baisse du nombre de réplicas et crée immédiatement un nouveau Pod pour atteindre l'état souhaité (`replicas: 2`).

## Tâche 6
```bash
kubectl delete rs nginx-rs
kubectl get pods
```
Il y a maintenant **0** Pod. La suppression du ReplicaSet supprime tous les Pods qu'il gère (garbage collection des Pods dont il est propriétaire).
