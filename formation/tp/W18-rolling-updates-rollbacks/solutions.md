# W18 : Rolling Updates & Rollbacks — Solutions

## Tâche 1
```bash
kubectl create deployment webapp --image=nginx:1.19 --replicas 10
```
> Note : `kubectl create deployment --image=nginx:1.19` nomme le conteneur **`nginx`** (dérivé du nom de l'image), pas `webapp`. C'est ce nom qu'il faut utiliser dans `kubectl set image` (Tâche 5).

## Tâche 2
```bash
kubectl get deployments -o wide   # READY 10/10, IMAGE nginx:1.19 (la colonne IMAGE nécessite -o wide)
```

## Tâche 3
```bash
kubectl describe deployment webapp
```
La stratégie par défaut est **RollingUpdate** avec `maxUnavailable: 25%` et `maxSurge: 25%`.

## Tâche 4
```bash
kubectl get deployment webapp -o yaml > deployment.yaml
```
Modifiez le fichier :
```yaml
spec:
  strategy:
    type: Recreate   # ⚠️ remplacez le BLOC ENTIER strategy : si vous conservez un sous-bloc rollingUpdate: avec Recreate, l'API rejette (« may not be specified when strategy type is 'Recreate' »)
  template:
    spec:
      containers:
      - name: nginx          # le conteneur créé par `create deployment --image=nginx:1.19` s'appelle `nginx`
        image: nginx:1.20
```
```bash
kubectl apply -f deployment.yaml
kubectl get pods -w
```
Avec `Recreate`, **tous** les anciens Pods sont d'abord supprimés, puis les nouveaux sont créés — il y a une interruption de service. Avec RollingUpdate, les anciens et les nouveaux Pods coexistent pendant la mise à jour (pas d'interruption).

## Tâche 5
```bash
kubectl set image deployment/webapp nginx=nginx:1.21
# ou, sans connaître le nom du conteneur :
kubectl set image deployment/webapp *=nginx:1.21
```

## Tâche 6
```bash
kubectl rollout status deployment/webapp
# En attente du deployment ... successfully rolled out
```

## Tâche 7
```bash
kubectl rollout history deployment/webapp   # révision 1 (1.19), 2 (1.20), 3 (1.21)
```

## Tâche 8
```bash
kubectl rollout undo deployment/webapp
kubectl rollout status deployment/webapp
kubectl rollout history deployment/webapp
kubectl get deployment webapp -o jsonpath='{.spec.template.spec.containers[0].image}'
# nginx:1.20 (révision précédente)
```

## Tâche 9
```bash
kubectl rollout undo deployment/webapp --to-revision=1
```
Revient directement au manifeste de la révision 1 (`nginx:1.19`).
