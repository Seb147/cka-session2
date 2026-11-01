# W27: NetworkPolicies (Recipes) — Solutions

## Tâche 1
```bash
kubectl run api --image=nginx --labels="app=bookstore,role=api" --expose --port=80
kubectl run frontend --image=nginx --labels="app=webapp,role=frontend" --restart=Never
```

## Tâche 2
```bash
kubectl exec frontend -- curl -s api   # fonctionne (page d'accueil nginx)
```

## Tâche 3 (recette 02 : limiter le trafic à une application)
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-allow-bookstore
spec:
  podSelector:
    matchLabels:
      app: bookstore
      role: api
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: bookstore
```
Le `podSelector` sous `from` sélectionne les Pods sources **dans le même namespace**.

## Tâche 4
```bash
kubectl exec frontend -- curl -s api         # bloqué (timeout)
kubectl run bookstore-client --image=nginx --labels="app=bookstore" --restart=Never
kubectl exec bookstore-client -- curl -s api # fonctionne
```

## Tâche 5
- Résolution DNS en egress : kube-dns/CoreDNS serait bloqué lui aussi, donc même les destinations autorisées ne pourraient plus être résolues par nom. Ajoutez toujours une règle egress autorisant UDP/TCP 53 vers les Pods DNS (`namespaceSelector: kube-system` + `podSelector: k8s-app: kube-dns`).
- Ajoutez les deux sources dans la même liste `from` — les entrées sont combinées en OU :
```yaml
  ingress:
  - from:
    - podSelector: {matchLabels: {app: bookstore}}
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: staging}}
```
