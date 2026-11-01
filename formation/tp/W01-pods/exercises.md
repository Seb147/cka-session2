# W01 : Pods — Exercices

## Tâche 1 — Créer un Pod
Créez un Pod nommé `web-pod` en utilisant l'image `busybox`. Le conteneur doit exécuter la commande `sleep 3600`.

## Tâche 2 — Supprimer le Pod
Supprimez le Pod que vous venez de créer.

## Tâche 3 — Forcer la suppression d'un Pod
Créez à nouveau un Pod, puis forcez sa suppression (en ignorant l'arrêt gracieux).

## Tâche 4 — Créer un Pod à partir d'un fichier avec une mauvaise image
Créez un fichier de manifest nommé `pod.yaml` décrivant un Pod nommé `oregan` utilisant l'image `lighttpd-wrong` (cette image n'existe pas). Appliquez-le avec `kubectl apply -f pod.yaml`.

- Vérifiez le statut du Pod. Dans quel état se trouve-t-il ? Pourquoi ?
- Bonus : que se passe-t-il si le nom de l'image contient des majuscules (par exemple `lighttpdWRONG`) ?

## Tâche 5 — Corriger l'image
Modifiez le Pod et remplacez l'image `lighttpd-wrong` par `httpd`.

## Tâche 6 — Inspecter
- Combien de Pods avons-nous maintenant ? (`kubectl get pods`)
- Sur quels nœuds tournent les Pods ? (`kubectl get pods -o wide`)
