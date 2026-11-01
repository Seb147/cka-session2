# W14 : Sondes Readiness et Liveness — Solutions

## Tâche 1
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: readiness-demo
spec:
  containers:
  - name: readiness-demo-container
    image: busybox
    command:
    - sh
    - -c
    - cat /tmp/ready; sleep 30; touch /tmp/ready; sleep 3600
    readinessProbe:
      exec:
        command: ["cat", "/tmp/ready"]
      initialDelaySeconds: 5
      periodSeconds: 5
```
```bash
kubectl describe pod readiness-demo
# Endpoints non prêts / Readiness probe failed: open /tmp/ready: no such file
kubectl get pods -w    # READY 0/1 -> 1/1 dès que /tmp/ready existe
```
Tant que la sonde échoue, le Pod est **non prêt (not ready)** : il est retiré des endpoints du Service mais n'est pas redémarré.

## Tâche 2
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: nginx-live
spec:
  containers:
  - name: nginx
    image: nginx
    livenessProbe:
      httpGet:
        path: /
        port: 80
      initialDelaySeconds: 10
      periodSeconds: 5
```
```bash
kubectl describe pod nginx-live   # Liveness: http-get http://:80/
kubectl get pods -w
# Fait répondre nginx en 500 -> la sonde liveness échoue
kubectl exec nginx-live -- sh -c "printf 'server { listen 80; location = / { return 500; } }\n' > /etc/nginx/conf.d/broken.conf && nginx -s reload"
# La sonde liveness échoue -> "Killing container" -> RESTARTS augmente
```
> Attention 1 : remplacer le contenu de `/usr/share/nginx/html/index.html` par un texte quelconque **ne fait pas** échouer la sonde — un `httpGet` juge la réponse par son code HTTP, et nginx continue de répondre 200 quel que soit le contenu. C'est le code 5xx (ou une connexion refusée) qui déclenche `Liveness probe failed` puis le redémarrage.
> Attention 2 : le bloc de configuration injecté doit être un `server { }` complet — un `location` seul dans `/etc/nginx/conf.d/` est refusé au reload (`"location" directive is not allowed here`) et nginx continue de répondre 200.
Une sonde liveness en échec **redémarre** le conteneur (le kubelet le tue), contrairement à une sonde readiness en échec qui retire seulement le Pod des endpoints du Service.
