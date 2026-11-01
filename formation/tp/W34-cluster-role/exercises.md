# W34: ClusterRole — Exercices

Vous êtes administrateur Kubernetes et on vous demande de créer un ClusterRole qui permettra à certains utilisateurs de **lister les Pods dans tous les namespaces**, et de **créer, mettre à jour et supprimer des Pods dans un namespace spécifique nommé « production »**.

## Tâche 1 — Créer le ClusterRole
Créez un ClusterRole avec les permissions nécessaires :
- `list` les Pods (portée cluster-wide)

## Tâche 2 — Créer le RoleBinding pour production
Créez un RoleBinding (ou un second Role) accordant `create`, `update` et `delete` sur les Pods **uniquement dans le namespace `production`**, et liez-le à un utilisateur spécifique.

## Tâche 3 — Lier le ClusterRole
Créez un ClusterRoleBinding pour attribuer le ClusterRole de la Tâche 1 au même utilisateur.

## Tâche 4 — Vérification
```bash
kubectl auth can-i list pods --as <user>                    # oui (cluster-wide)
kubectl auth can-i create pods --as <user> -n production    # oui
kubectl auth can-i create pods --as <user> -n default       # non
```

## Questions
- Que se passe-t-il lorsqu'un ClusterRole est référencé par un RoleBinding au lieu d'un ClusterRoleBinding ?
- Un ClusterRole peut-il accorder des permissions uniquement dans un seul namespace ?
