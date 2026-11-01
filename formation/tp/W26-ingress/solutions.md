# W26 : Ingress — Solutions

## Mise en place
```bash
export USER=$(whoami)
sed -i -re 's|\$\{USER\}|'"${USER}"'|g' *.yaml
kubectl create namespace training-${USER}
kubectl config set-context --current --namespace training-${USER}
kubectl create deployment training-${USER}-deploy --image=nginx
```

## Tâche 1
```bash
kubectl expose deployment training-${USER}-deploy --port=80 --target-port=80
kubectl get service
curl http://<cluster-ip>
```

## Tâche 2
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: training-ingress
spec:
  ingressClassName: traefik   # k3s embarque Traefik (classe `traefik`) ; sur un cluster avec ingress-nginx, utilisez `nginx`
  rules:
  - host: training.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: training-${USER}-deploy
            port:
              number: 80
```
```bash
kubectl apply -f training-ingress.yaml
```

## Tâche 3
```bash
kubectl get ingress
# CLASS host                   ADDRESS        PORTS
#      training.example.com   <controllerIP> 80
curl -H "Host: training.example.com" http://<ingress_controller_ip>/
```

## Questions
- Un Service NodePort expose **un seul service** via un port élevé sur chaque node. Un Ingress est un **routeur L7** : il centralise le routage HTTP(S) par hôte/chemin pour de nombreux services, avec terminaison TLS, derrière un point d'entrée unique.
- `ingressClassName` sélectionne quel **contrôleur** Ingress (implémentation) traite la ressource Ingress.
