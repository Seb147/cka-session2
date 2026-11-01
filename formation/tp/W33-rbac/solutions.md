# W33: RBAC — Solutions

## Tâche 1
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: default
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["list"]
```

## Tâche 2
```bash
kubectl get roles -n default
kubectl describe role pod-reader -n default
```

## Tâche 3
```bash
kubectl delete role pod-reader -n default
```

## Tâche 4
```bash
kubectl auth can-i list jobs --as admin-user --namespace prod
# no
```

## Tâche 5
- Un Role est **namespacé** (n'accorde l'accès que dans un seul namespace) ; un ClusterRole a une **portée cluster** et peut aussi accorder l'accès à des ressources de portée cluster (nœuds, PV, CRD).
- L'impersonation exige que l'appelant détienne le verbe `impersonate` sur `users` (et/ou `groups`, `serviceaccounts`, `userextras`) dans le **groupe core (`""`)** — vérifié empiriquement : la règle avec `apiGroups: [""]` accorde `can-i impersonate users` → yes, la même avec `apiGroups: ["authorization.k8s.io"]` → no. Typiquement accordé aux administrateurs du cluster.
