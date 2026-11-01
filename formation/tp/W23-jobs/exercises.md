# W23 : Jobs — Exercices

## Tâche 1 — Créer un Job
Créez un Job nommé `random-failure-job` avec la spécification suivante :

- image : `busybox`
- command : `sh -c "exit $(($RANDOM % 2))"` (échoue ~50 % du temps)
- `completions: 3`
- `parallelism: 3`
- `restartPolicy: OnFailure`

## Tâche 2 — Observer le Job
```bash
kubectl get jobs -w
kubectl get pods -w
```
- Attendez que `COMPLETIONS` atteigne `3/3`. Que se passe-t-il pour les pods en échec ?

## Tâche 3 — Inspecter
```bash
kubectl describe job random-failure-job
kubectl logs <pod-name>
```
- Que montrent les compteurs `Succeeded` et `Failed` ?

## Tâche 4 — Questions
- Quelle est la différence entre `completions` et `parallelism` ?
- Que contrôlerait `backoffLimit` ici ?
- Que devient le pod d'un Job lorsque le Job se termine ?
