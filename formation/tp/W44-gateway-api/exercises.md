# W44: Gateway API — Exercices

## Mise en place — Installer NGINX Gateway Fabric comme contrôleur

```bash
# Installer les ressources de la Gateway API (CRDs)
kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v1.5.1" | kubectl apply -f -

# Déployer les CRDs de NGINX Gateway Fabric
kubectl apply -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v1.6.1/deploy/crds.yaml

# Déployer NGINX Gateway Fabric
kubectl apply -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v1.6.1/deploy/nodeport/deploy.yaml

# Vérifier le Deployment
kubectl get pods -n nginx-gateway

# Afficher le Service nginx-gateway
kubectl get svc -n nginx-gateway nginx-gateway -o yaml

# Exposer les ports 30080 (HTTP) et 30081 (HTTPS)
kubectl patch svc nginx-gateway -n nginx-gateway --type='json' -p='[
  {"op": "replace", "path": "/spec/ports/0/nodePort", "value": 30080},
  {"op": "replace", "path": "/spec/ports/1/nodePort", "value": 30081}
]'
```

## Tâche 1 — Créer la Gateway
Créez une ressource Gateway Kubernetes avec les spécifications suivantes :

- Nom : `web-gw`
- Namespace : `engineering`
- Nom de la classe de Gateway : `nginx`
- Listener :
  - protocole : `HTTP`
  - port : `80`
  - nom : `http`
  - routes autorisées : **tous les namespaces**

## Tâche 2 — Créer l'HTTPRoute
Créez une ressource HTTPRoute nommée `app-route` :

- Attachez-la à la Gateway nommée `web-gw`.
- Routez tout le trafic dont le chemin commence par `/` vers le Service existant `frontend-svc`.
- Utilisez le port 80 du Service.
- Créez la ressource dans le namespace `engineering`.

## Tâche 3 — Vérifier
```bash
kubectl get gateway -n engineering
kubectl get httproute -n engineering
kubectl describe httproute app-route -n engineering
```
Puis interrogez le contrôleur via le NodePort (30080) avec un en-tête Host approprié.

## Questions
- Quels problèmes de l'API Ingress la Gateway API résout-elle ?
- Que permet `allowedRoutes` avec `From: All` ?
