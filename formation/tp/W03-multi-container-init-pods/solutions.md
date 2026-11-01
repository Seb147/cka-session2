# W03 : Pods multi-conteneurs & Init Pods — Solutions

## Tâche 1
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: w3test
spec:
  initContainers:
  - name: init-myservice
    image: busybox
    command: ["sh", "-c", "sleep 2"]
  containers:
  - name: cerise
    image: ubuntu
    command: ["sh", "-c", "sleep 3600"]
  - name: rubis
    image: postgres
    env:
    - name: POSTGRES_PASSWORD
      value: changeme
```
> Les noms de Pod doivent être en minuscules (RFC 1123) : `W3Test` serait rejeté par l'API (`Invalid value: "W3Test": a lowercase RFC 1123 subdomain`).

## Tâche 2
```bash
kubectl apply -f w3test.yaml
kubectl get pods                # INIT : 0/1 -> 1/1 puis READY : 0/2 -> 2/2
kubectl describe pod w3test
kubectl logs w3test -c init-myservice
```
La colonne `INIT` montre le conteneur init progressant de `0/1` à `1/1` ; une fois terminé, les deux conteneurs principaux démarrent (`2/2`).
> Sans `POSTGRES_PASSWORD`, le conteneur `postgres` s'arrête immédiatement : le Pod resterait bloqué en `1/2` avec `rubis` en `Error`/`CrashLoopBackOff` et READY jamais à `2/2`.

## Tâche 3
Dans `kubectl describe pod w3test`, le conteneur init atteint l'état `Completed` avant que les conteneurs principaux n'affichent `Started`.

- **Oui** — les conteneurs init s'exécutent séquentiellement et doivent tous se terminer avec succès avant que les conteneurs applicatifs ne démarrent. Ils partagent le même réseau et les mêmes volumes que les conteneurs principaux.
- Si un conteneur init échoue, le Pod est redémarré selon la `restartPolicy` ; le Pod reste dans l'état `Init:Error` / `Init:CrashLoopBackOff` et les conteneurs applicatifs ne démarrent jamais.
