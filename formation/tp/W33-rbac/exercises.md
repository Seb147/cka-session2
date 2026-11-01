# W33: RBAC — Exercices

## Tâche 1 — Créer un Role
Créez un Role qui autorise **le listing des Pods** dans un namespace spécifique (par ex. `default`).

## Tâche 2 — Lister les roles
Listez les roles disponibles dans ce namespace.

## Tâche 3 — Supprimer le role
Supprimez le role que vous avez créé.

## Tâche 4 — Vérification par impersonation
Vérifiez si un utilisateur spécifique (`admin-user`) peut **lister les jobs** dans le namespace `prod` :

```bash
kubectl auth can-i list jobs --as admin-user --namespace prod
```
(Réponse : `no` sauf si un binding l'accorde.)

## Tâche 5 — Questions
- Quelle est la différence entre un Role et un ClusterRole ?
- Que requiert l'impersonation de `kubectl auth can-i` (`--as`) pour fonctionner ?
