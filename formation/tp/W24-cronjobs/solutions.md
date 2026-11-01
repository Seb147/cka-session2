# W24 : CronJobs — Solutions

## Tâche 1
```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: random-failure-cronjob
spec:
  schedule: "* * * * *"
  jobTemplate:
    spec:
      completions: 3
      parallelism: 3
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: hello
            image: busybox
            command: ["sh", "-c", "echo Hello Kubernetes! && sleep 30"]
```

## Tâche 2
```bash
kubectl get cronjobs
kubectl get jobs -w    # un nouveau job random-failure-cronjob-<timestamp> chaque minute
kubectl get pods -w
```

## Tâche 3
```bash
kubectl patch cronjob random-failure-cronjob -p '{"spec":{"suspend":true}}'
kubectl patch cronjob random-failure-cronjob -p '{"spec":{"suspend":false}}'
kubectl delete cronjob random-failure-cronjob
```

## Tâche 4
- `startingDeadlineSeconds` : si un Job planifié n'est pas démarré dans cette fenêtre (par ex. contrôleur arrêté), il est **ignoré** et compté comme manqué. Sans cette option, toutes les planifications manquées finissent par être exécutées.
- `concurrencyPolicy` : `Allow` (défaut — Jobs concurrents autorisés), `Forbid` (ignore si le précédent tourne encore), `Replace` (tue le Job en cours et en démarre un nouveau).
- Les planifications manquées sont comptées ; si plus de 100 sont manquées, un évènement d'avertissement `TooManyMissedSchedules` est émis et le CronJob cesse de planifier.
