# W44: Gateway API — Solutions

## Mise en place
Exécutez les commandes de l'énoncé de l'exercice. `kubectl get pods -n nginx-gateway` doit montrer le Pod `nginx-gateway` en état Running.

## Tâche 1
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: web-gw
  namespace: engineering
spec:
  gatewayClassName: nginx
  listeners:
  - name: http
    protocol: HTTP
    port: 80
    allowedRoutes:
      namespaces:
        from: All
```

## Tâche 2
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: app-route
  namespace: engineering
spec:
  parentRefs:
  - name: web-gw            # attachement à la Gateway
    namespace: engineering
  hostnames:
  - www.example.com
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: frontend-svc
      port: 80
```

## Tâche 3
```bash
kubectl get gateway -n engineering
kubectl get httproute -n engineering
kubectl describe httproute app-route -n engineering
curl -H "Host: www.example.com" http://<node-ip>:30080/
```

## Questions
- L'API Ingress repose sur des annotations (comportements spécifiques à chaque implémentation, pas de séparation des rôles entre namespaces, verbes de routage limités). La Gateway API fournit des ressources orientées rôles (GatewayClass/Gateway/Route), une configuration portable, du routage pondéré, la correspondance sur les en-têtes et la répartition de trafic nativement.
- `allowedRoutes: From: All` permet aux HTTPRoutes de **n'importe quel namespace** de s'attacher à ce listener de la Gateway (sous réserve que ces routes le référencent dans leurs propres `parentRefs`) ; la valeur par défaut `SameNamespace` restreint l'attachement au namespace de la Gateway. (`From: Selector` permet un ensemble de namespaces sélectionnés par label.)
