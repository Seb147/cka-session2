# W01 : Pods — Solutions

## Tâche 1
```bash
kubectl run web-pod --image=busybox --restart=Never -- sleep 3600
```
Ou en YAML :
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web-pod
spec:
  containers:
  - name: web
    image: busybox
    command: ["sleep", "3600"]
```
```bash
kubectl apply -f pod.yaml
```

## Tâche 2
```bash
kubectl delete pod web-pod
```

## Tâche 3
```bash
kubectl run web-pod --image=busybox --restart=Never -- sleep 3600
kubectl delete pod web-pod --force --grace-period=0
```
`--force --grace-period=0` ignore l'arrêt gracieux et tue le Pod immédiatement.

## Tâche 4
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: oregan
spec:
  containers:
  - name: oregan
    image: lighttpd-wrong
```
```bash
kubectl apply -f pod.yaml
```
Le Pod affiche `ErrImagePull` / `ImagePullBackOff` car l'image `lighttpd-wrong` n'existe dans aucun registry.

**Bonus** : avec un nom d'image en majuscules (par exemple `lighttpdWRONG`), l'état est `InvalidImageName` et non `ErrImagePull` : la référence d'image doit être en minuscules (RFC 1123), le kubelet échoue avant même de contacter le registry (`Failed to apply default image tag ... must be lowercase`). ⚠️ Ce comportement ne s'observe que via un manifest YAML (`kubectl apply`) : `kubectl run --image=lighttpdWRONG` est rejeté côté client (`invalid reference format`) avant même la création du Pod.

## Tâche 5
```bash
kubectl edit pod oregan   # ou : kubectl set image pod/oregan *=httpd
```
Remplacez `image: lighttpd-wrong` par `image: httpd`, sauvegardez, et le conteneur est recréé par le kubelet (le Pod lui-même n'est pas recréé).
> Note : l'image `lighttpd` seule n'existe pas sur Docker Hub (un Pod la référençant resterait en `ImagePullBackOff`) ; utilisez `httpd`, `nginx` ou `sebp/lighttpd`.

## Tâche 6
```bash
kubectl get pods
kubectl get pods -o wide   # la colonne NODE indique le nœud sur lequel chaque Pod s'exécute
```
