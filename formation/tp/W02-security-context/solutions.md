# W02 : SecurityContext — Solutions

## Tâche 1
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: hello
spec:
  securityContext:
    runAsUser: 1010
  containers:
  - name: hello
    image: busybox
    command: ["tail", "-f", "/dev/null"]
```

## Tâche 2
```bash
kubectl exec -it hello -- ps aux
```
La colonne `USER` affiche `1010` pour le processus `tail -f /dev/null`, ce qui prouve que le Pod s'exécute sous l'UID 1010.

## Tâche 3
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: hello
spec:
  containers:
  - name: hello
    image: busybox
    command: ["tail", "-f", "/dev/null"]
    securityContext:
      runAsUser: 1010
```
```bash
kubectl delete pod hello && kubectl apply -f hello.yaml   # securityContext immuable : delete + recréation (apply/patch rejetés par l'API)
kubectl exec -it hello -- ps aux   # USER vaut toujours 1010
```
Un `securityContext` au niveau du Pod s'applique à **tous** les conteneurs du Pod (et aux volumes) ; un `securityContext` au niveau du conteneur le surcharge pour ce conteneur spécifique uniquement.

## Tâche 4
```yaml
    securityContext:
      runAsUser: 1010
      capabilities:
        add: ["SYS_TIME"]
```
```bash
kubectl exec -it hello -- sh -c 'grep CapEff /proc/1/status'
kubectl exec -it hello -- sh -c 'grep CapBnd /proc/1/status'
```
(Comme pour la Tâche 3, ajouter une capability modifie le `securityContext` : supprimez et recréez le Pod.)
Le bit `SYS_TIME` apparaît dans l'ensemble des capabilities. Attention : avec `runAsUser: 1010` (utilisateur non-root), `SYS_TIME` apparaît dans `CapBnd` (bounding set, autorisé) mais **pas** dans `CapEff` (effective) — un processus non-root n'acquiert pas les capabilities au démarrage. Testé sans `runAsUser` (root), le bit est bien présent dans `CapEff`. Les capabilities ne peuvent être définies qu'au niveau du conteneur, jamais au niveau du Pod.
