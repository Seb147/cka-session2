# W45: Stratégie Blue-Green — Solutions

## Tâche 1
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-blue
spec:
  replicas: 3
  selector:
    matchLabels: {app: nginx, version: blue}
  template:
    metadata:
      labels: {app: nginx, version: blue}
    spec:
      containers:
      - name: nginx
        image: nginx:1.22
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-green
spec:
  replicas: 3
  selector:
    matchLabels: {app: nginx, version: green}
  template:
    metadata:
      labels: {app: nginx, version: green}
    spec:
      containers:
      - name: nginx
        image: nginx:1.23
```

## Tâche 2
```yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  selector:
    app: nginx
    version: blue
  ports:
  - port: 80
    targetPort: 80
```
```bash
kubectl get endpoints nginx-service   # uniquement les 3 IPs des Pods blue
```

## Tâche 3
```bash
kubectl patch service nginx-service -p '{"spec":{"selector":{"app":"nginx","version":"green"}}}'
kubectl get endpoints nginx-service   # désormais uniquement les IPs des Pods green
```
La bascule est instantanée : le sélecteur du Service ne correspond plus qu'aux Pods green.

## Tâche 4
```bash
kubectl patch service nginx-service -p '{"spec":{"selector":{"app":"nginx","version":"blue"}}}'
```

## Questions
- Les deux versions tournent **simultanément** et la bascule consiste en un seul changement de sélecteur du Service — instantané, avec un chemin de rollback immédiat (repatcher vers l'autre sélecteur), sans interruption de service ni état de déploiement partiel.
- Les Pods blue continuent de **tourner** pendant la phase green ; ils ne consomment que des ressources jusqu'à ce qu'ils soient réduits ou supprimés une fois green validé.
