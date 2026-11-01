# W22 : NetworkPolicies — Solutions

## Étape 1
```yaml
# deny-all-ingress.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all-ingress
spec:
  podSelector: {}      # tous les pods du namespace
  policyTypes: ["Ingress"]
  ingress: []          # vide = tout refuser
```
```bash
kubectl exec -it client -- wget -O- test   # échec : connection refused (k3s/kube-router) ou timeout selon le CNI
```
Une liste `ingress` vide avec `policyTypes: Ingress` bloque **tout** le trafic entrant vers les pods sélectionnés.
> Le pod `client` doit être en image `busybox` (ou utiliser `curl` avec l'image `nginx`) : l'image `nginx` seule ne fournit pas `wget`.
> Note : supprimez cette policy deny-all **dès l'Étape 2** — avec un `podSelector: {}` elle bloque aussi le pod `apiserver` de l'Étape 2 (les policies s'additionnent : l'union des règles allow reste vide) comme le pod `web` de l'Étape 3 ; le scénario « réussi puis bloqué » ne serait pas reproductible si on la laisse en place.

## Étape 2
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: bookstore-api-allow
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
    ports:
    - protocol: TCP
      port: 80
```
Un pod labellisé `app=bookstore` peut joindre `apiserver` ; aucun autre pod ne le peut.
```bash
# Test (par IP du pod : un pod sans Service n'a pas d'entrée DNS)
POD_IP=$(kubectl get pod apiserver -o jsonpath='{.status.podIP}')
kubectl run client-ok --image=busybox --labels=app=bookstore --restart=Never --rm -it -- wget -qO- --timeout=5 $POD_IP   # réussit
kubectl run client-ko --image=busybox --restart=Never --rm -it -- wget -qO- --timeout=5 $POD_IP                          # timeout/échec
```

## Étape 3
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: web-allow-from-default
  namespace: default
spec:
  podSelector:
    matchLabels:
      app: web
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: default
```
```bash
# le pod dragon doit être en image fournissant curl (ex. curlimages/curl) : busybox n'a que wget
kubectl run dragon --image=curlimages/curl --namespace=dragon --restart=Never -- sleep 3600
kubectl exec -it dragon --namespace=dragon -- curl http://web.default.svc.cluster.local:80
# échoue (connection refused / timeout selon le CNI) -> le trafic depuis le namespace dragon est désormais bloqué
```

## Questions
- Un plugin CNI qui prend en charge l'application des NetworkPolicies (Calico, Cilium, Weave…). Sans cela, les objets NetworkPolicy existent mais ne font rien.
- Un pod **non sélectionné** par une NetworkPolicy est totalement ouvert (tout l'ingress et l'egress autorisés). Dès qu'une policy sélectionne un pod, la direction (`Ingress`/`Egress`) qu'elle déclare devient **refusée par défaut**.
