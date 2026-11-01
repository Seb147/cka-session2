# W04 : Pod Logging — Exercices

## Tâche 1 — Générer et suivre des logs
Créez un Pod nommé `log-generator` utilisant l'image `busybox` qui émet continuellement des lignes de log, par exemple :

```
sh -c 'while true; do echo "$(date) INFO: log generator alive"; sleep 1; done'
```

Suivez ensuite les logs du Pod en temps réel : `kubectl logs -f log-generator`

## Tâche 2 — Métriques de ressources
- Affichez la consommation CPU/mémoire de tous les Pods : `kubectl top pod`
- Affichez la consommation CPU/mémoire de tous les nœuds : `kubectl top nodes`

> Remarque : `kubectl top` nécessite que le metrics-server soit installé dans le cluster.

## Tâche 3 — Questions
- Quelle est la différence entre `kubectl logs` et `kubectl top` ?
- Comment récupérer les logs d'une instance **précédente** d'un conteneur (conteneur ayant planté) ?
