# W34: ClusterRole — Solutions

## Tâche 1
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: pod-lister-all-namespaces
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["list"]
```

## Tâche 2
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-editor-production
  namespace: production
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["create", "update", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pod-editor-production-binding
  namespace: production
subjects:
- kind: User
  name: devops
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pod-editor-production
  apiGroup: rbac.authorization.k8s.io
```

## Tâche 3
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: pod-lister-all-namespaces-binding
subjects:
- kind: User
  name: devops
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: pod-lister-all-namespaces
  apiGroup: rbac.authorization.k8s.io
```

## Tâche 4
```bash
kubectl auth can-i list pods --as devops                    # oui
kubectl auth can-i create pods --as devops -n production    # oui
kubectl auth can-i create pods --as devops -n default       # non
```

## Questions
- Un RoleBinding référençant un ClusterRole **limite les permissions du ClusterRole au namespace du RoleBinding** — les permissions ne s'appliquent que là.
- Oui : définissez le ClusterRole avec les permissions et référencez-le depuis un RoleBinding dans le namespace cible (c'est exactement ce que réalise le schéma des Tâches 2/3) ; le ClusterRole lui-même reste réutilisable.
