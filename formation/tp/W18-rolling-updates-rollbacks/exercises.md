# W18 : Rolling Updates & Rollbacks — Exercices

## Tâche 1 — Créer le deployment
Créez un deployment nommé `webapp` avec 10 réplicas et l'image `nginx:1.19` :

```bash
kubectl create deployment webapp --image=nginx:1.19 --replicas 10
```

## Tâche 2 — Vérifier le deployment
```bash
kubectl get deployments
```

## Tâche 3 — Décrire le deployment
Inspectez le deployment. Quelle est la stratégie par défaut ?

```bash
kubectl describe deployment webapp
# StrategyType:          RollingUpdate
# RollingUpdateStrategy: 25% max unavailable, 25% max surge
```

## Tâche 4 — Mise à jour via le fichier, stratégie Recreate
Exportez/modifiez le manifeste du deployment : changez la stratégie en `Recreate` **et** l'image en `nginx:1.20`, puis appliquez :

```bash
kubectl apply -f deployment.yaml
```
- Observez `kubectl get pods -w` : comment se comporte `Recreate` par rapport à RollingUpdate ?

## Tâche 5 — Mise à jour via la ligne de commande
```bash
kubectl set image deployment/webapp nginx=nginx:1.21
# (le conteneur créé par `create deployment --image=nginx:1.19` s'appelle `nginx` ;
#  vous pouvez utiliser `*` pour cibler tous les conteneurs)
```

## Tâche 6 — Statut du rollout
```bash
kubectl rollout status deployment/webapp
```

## Tâche 7 — Historique du rollout
```bash
kubectl rollout history deployment/webapp
```

## Tâche 8 — Rollback
```bash
kubectl rollout undo deployment/webapp
```
Vérifiez à nouveau le statut et l'historique. Quelle image est désormais exécutée ?

## Tâche 9 — Bonus
Revenez à une révision spécifique (`--to-revision=1`).
