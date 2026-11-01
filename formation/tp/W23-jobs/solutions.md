# W23 : Jobs — Solutions

## Tâche 1
```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: random-failure-job
spec:
  completions: 3
  parallelism: 3
  template:
    spec:
      restartPolicy: OnFailure
      containers:
      - name: runner
        image: busybox
        command: ["sh", "-c", "exit $(($RANDOM % 2))"]
```

## Tâche 2
```bash
kubectl get jobs -w
# NAME                 COMPLETIONS   DURATION   AGE
# random-failure-job   3/3           12s        12s
kubectl get pods -w
```
Avec `restartPolicy: OnFailure`, les pods en échec sont **redémarrés dans le même pod** (le compteur `RESTARTS` augmente) ; avec `restartPolicy: Never`, le Job crée de **nouveaux pods** à la place. Dans les deux cas, le Job continue jusqu'à ce que 3 exécutions se terminent avec succès.

## Tâche 3
```bash
kubectl describe job random-failure-job
# Succeeded: 3, Failed: 0 (avec restartPolicy: OnFailure les échecs sont des
# redémarrages in-place ; le compteur Failed resterait > 0 avec restartPolicy: Never)
```

## Tâche 4
- `completions` est le **nombre total** de terminaisons réussies de pods requis pour que le Job se termine. `parallelism` est le **nombre maximal de pods exécutés simultanément** à tout instant.
- `backoffLimit` est le nombre de tentatives autorisées avant que le Job ne soit marqué comme échoué (6 par défaut). Quand les pods en échec dépassent cette limite, le Job se termine avec `BackoffLimitExceeded`.
- Les pods terminés conservent les logs des conteneurs mais les conteneurs s'arrêtent (`Completed`/`Error`) ; ils sont conservés jusqu'à la suppression du Job ou jusqu'au déclenchement du nettoyage par `ttlSecondsAfterFinished`.
