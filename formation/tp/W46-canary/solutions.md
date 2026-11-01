# W46: Stratégie Canary — Solutions

## Tâche 1
Voir l'énoncé de l'exercice : kube-proxy répartit la charge équitablement entre les endpoints, donc la part de trafic de chaque version est égale à sa part du total des Pods.

## Tâche 2
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-stable
spec:
  replicas: 4
  selector:
    matchLabels: {app: nginx, version: stable}
  template:
    metadata:
      labels: {app: nginx, version: stable}
    spec:
      containers:
      - name: nginx
        image: nginx:1.22
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-canary
spec:
  replicas: 1
  selector:
    matchLabels: {app: nginx, version: canary}
  template:
    metadata:
      labels: {app: nginx, version: canary}
    spec:
      containers:
      - name: nginx
        image: nginx:1.23
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  selector:
    app: nginx
  ports:
  - port: 80
    targetPort: 80
```

## Tâche 3
```bash
kubectl run curlpod --image=curlimages/curl --restart=Never -it -- sh
# la page d'accueil par défaut de nginx ne contient pas la chaîne « version » :
# distinguez stable/canary par l'en-tête Server (ou du contenu custom par version)
# for i in $(seq 1 20); do curl -si nginx-service | grep -i server; done
# -> alternance de "Server: nginx/1.22.x" (stable) et "Server: nginx/1.23.x" (canary)
```
Environ 20 % des réponses viennent du canary (sur un échantillon suffisamment grand — sur 20 requêtes, un écart à 35 % est statistiquement plausible).

## Tâche 4
```bash
kubectl scale deployment nginx-canary --replicas=4
kubectl scale deployment nginx-stable --replicas=0
```
ou, si le canary a échoué :
```bash
kubectl delete deployment nginx-canary
```

## Questions
- La part de trafic n'est contrôlée que par le **nombre de Pods** — la granularité est grossière (1 Pod = 1/N du trafic), le canary doit pouvoir gérer une charge proportionnelle ; cela perturbe aussi les décisions d'autoscaling.
- Le routage pondéré au niveau Ingress/Gateway (par exemple les annotations canary de NGINX, la répartition de trafic HTTPRoute de la Gateway API avec `weight`) répartit le trafic **en pourcentage** au niveau du proxy, indépendamment du nombre de réplicas, avec un contrôle fin (par exemple 1 %).
