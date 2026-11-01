# W13 : Node Selector & Node Affinity — Solutions

## Partie 1

### Tâche 1
```bash
kubectl label nodes <node-name> disktype=ssd
kubectl get nodes --show-labels
```

### Tâche 2
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: mypod
spec:
  nodeSelector:
    disktype: ssd
  containers:
  - name: nginx
    image: nginx
```
`mypod` est placé uniquement sur les nœuds portant le label `disktype=ssd`.

## Partie 2

### Tâche 3
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: affinity-required
spec:
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
        - matchExpressions:
          - key: environment
            operator: In
            values: ["production"]
  containers:
  - name: nginx
    image: nginx
```

### Tâche 4
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: affinity-preferred
spec:
  affinity:
    nodeAffinity:
      preferredDuringSchedulingIgnoredDuringExecution:
      - weight: 1
        preference:
          matchExpressions:
          - key: environment
            operator: In
            values: ["dev"]
  containers:
  - name: nginx
    image: nginx
```

### Tâche 5
- `required...` est **obligatoire** : si aucun nœud ne correspond, le Pod reste en Pending. `preferred...` est une préférence **souple** : le scheduler essaie de trouver une correspondance, mais place quand même le Pod si rien ne correspond (via le weight).
- `IgnoredDuringExecution` signifie que modifier les labels des nœuds après le démarrage du Pod ne l'évince **pas** ; la règle ne s'applique qu'au moment du placement.
- La node affinity prend en charge les opérateurs (`In`, `NotIn`, `Exists`, `DoesNotExist`, `Gt`, `Lt`) ainsi que plusieurs `nodeSelectorTerms` / weights — choses que `nodeSelector` (simple égalité de label) ne peut pas exprimer.
