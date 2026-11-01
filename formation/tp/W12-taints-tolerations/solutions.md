# W12 : Taints and Tolerations — Solutions

## Tâche 1
```bash
kubectl taint nodes node1 key=value:NoSchedule
kubectl describe node node1        # Taints: key=value:NoSchedule
kubectl get pods -o wide
```
Les nouveaux Pods (sans toleration correspondante) ne sont plus placés sur `node1`. Les Pods déjà en cours d'exécution ne sont pas évincés (seul `NoExecute` évince).

## Tâche 2
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: mytoleratedpod
spec:
  nodeSelector:
    kubernetes.io/hostname: node1
  tolerations:
  - key: "key"
    operator: "Equal"
    value: "value"
    effect: "NoSchedule"
  containers:
  - name: nginx
    image: nginx
```
```bash
kubectl describe pod mytoleratedpod -o wide   # NODE = node1
```

## Tâche 3
- `NoSchedule` : aucun nouveau Pod sur le nœud (les Pods en cours d'exécution restent).
- `PreferNoSchedule` : le scheduler essaie d'éviter le nœud, sans garantie.
- `NoExecute` : aucun nouveau Pod **et** les Pods existants sans toleration correspondante sont évincés immédiatement (avec un délai de grâce optionnel via `tolerationSeconds`).
