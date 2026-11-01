# W11 : Resource Requirements — Exercices

## Tâche 1 — Configurer les resource requests dans un Pod
Créez un Pod nommé `res-pod` (image `nginx`) et configurez les **resource requests** dans le conteneur :

- Requête CPU : `100m` (0,1 CPU)
- Requête mémoire : `256Mi` (256 MiB)

## Tâche 2 — Vérification
- Vérifiez les requests dans la spec du Pod : `kubectl describe pod res-pod`
- Regardez la section `Requests` dans la description du conteneur `Containers`.

## Tâche 3 — Ajouter des limits
Mettez à jour le Pod pour que le conteneur ait également des **limits** :

- Limite CPU : `250m`
- Limite mémoire : `512Mi`

## Tâche 4 — Questions
- Que se passe-t-il si un conteneur tente d'utiliser plus de mémoire que sa limite ?
- Que se passe-t-il si un nœud n'a plus de capacité disponible pour les ressources demandées ?
- Quelle est la différence entre un `request` et un `limit` ?
