# W05 : ReplicaSet — Exercices

## Tâche 1 — Créer un ReplicaSet
Créez un ReplicaSet nommé `nginx-rs` avec **3 réplicas** en utilisant l'image `nginx`. Utilisez un manifest YAML.

## Tâche 2 — Augmenter le nombre de réplicas
Passez le ReplicaSet à **5** réplicas avec `kubectl scale replicaset`.

## Tâche 3 — Réduire le nombre de réplicas
Ramenez le ReplicaSet à **2** réplicas avec `kubectl edit replicaset`.

## Tâche 4 — Supprimer un Pod
Supprimez l'un des Pods gérés par le ReplicaSet.

## Tâche 5 — Combien de Pods existent ?
Vérifiez combien de Pods existent. Expliquez ce qui s'est passé après la suppression.

## Tâche 6 — Supprimer le ReplicaSet
Supprimez le ReplicaSet, puis vérifiez combien de Pods existent. Expliquez la différence avec la Tâche 5.
