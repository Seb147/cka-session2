# W11 : Resource Requirements — Solutions

## Tâche 1
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: res-pod
spec:
  containers:
  - name: nginx
    image: nginx
    resources:
      requests:
        cpu: "100m"
        memory: "256Mi"
```

## Tâche 2
```bash
kubectl describe pod res-pod
# Containers -> nginx -> Requests: cpu: 100m, memory: 256Mi
```

## Tâche 3
```yaml
    resources:
      requests:
        cpu: "100m"
        memory: "256Mi"
      limits:
        cpu: "250m"
        memory: "512Mi"
```
Modifier `resources` d'un conteneur en cours d'exécution nécessite de supprimer et de recréer le Pod.

## Tâche 4
- Si un conteneur dépasse sa limite de **mémoire**, il est terminé (OOMKilled) et redémarré selon la `restartPolicy`. Un dépassement de CPU n'entraîne qu'une limitation (throttling), pas un arrêt.
- Si aucun nœud ne dispose d'assez de capacité non allouée pour satisfaire les requests, le Pod reste en **Pending** (événements `Insufficient cpu` / `Insufficient memory` par exemple).
- Un `request` est la quantité garantie réservée pour les décisions de placement (le kube-scheduler place les Pods en fonction des requests) ; un `limit` est le maximum que le conteneur peut consommer.
