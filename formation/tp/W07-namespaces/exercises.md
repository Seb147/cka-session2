# W07 : Namespaces — Exercices

## Tâche 1 — Créer un Namespace
Créez un Namespace nommé `dev-team` avec la commande impérative.

## Tâche 2 — Lister les Namespaces
Listez tous les Namespaces du cluster. Quels Namespaces existent par défaut ?

## Tâche 3 — Changer le Namespace du contexte courant
Basculez votre contexte kubectl courant vers le Namespace `dev-team`.

## Tâche 4 — Vérifier
Créez un Pod nommé `ns-test` (image `nginx`) sans spécifier de Namespace, puis listez les Pods. Dans quel Namespace le Pod a-t-il été créé ?

## Tâche 5 — Supprimer le Namespace
Revenez au Namespace `default`, puis supprimez le Namespace `dev-team`.

- Que devient le contenu du Namespace (les ressources qui s'y trouvaient) ?
