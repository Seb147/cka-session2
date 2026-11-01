# W24 : CronJobs — Exercices

## Tâche 1 — Créer un CronJob
Créez un CronJob nommé `random-failure-cronjob` :

- image : `busybox`
- command : `sh -c 'echo Hello Kubernetes! && sleep 30'`
- schedule : **toutes les minutes** (`* * * * *`)
- `completions: 3`, `parallelism: 3`
- `restartPolicy: OnFailure`

## Tâche 2 — Observer le CronJob
```bash
kubectl get cronjobs
kubectl get jobs -w
kubectl get pods -w
```
- Un nouveau Job est créé chaque minute. Chaque Job exécute 3 pods en parallèle.

## Tâche 3 — Gérer
- Suspendez le CronJob : `kubectl patch cronjob ...` (ou éditez `spec.suspend: true`).
- Reprenez-le.
- Supprimez-le.

## Tâche 4 — Questions
- À quoi servent `startingDeadlineSeconds` et `concurrencyPolicy` ?
- Que se passe-t-il si une heure planifiée est manquée (par ex. arrêt du contrôleur) ?
