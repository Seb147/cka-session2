# W09 : ServiceAccount — Solutions

## Tâche 1
```bash
kubectl create serviceaccount mon-serviceaccount
kubectl get serviceaccounts
```

## Tâche 2
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-lister
  namespace: default   # même namespace que le ServiceAccount
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pod-lister-binding
  namespace: default   # un RoleBinding ne s'applique qu'à son propre namespace
subjects:
- kind: ServiceAccount
  name: mon-serviceaccount
  namespace: default   # namespace où vit le ServiceAccount
roleRef:
  kind: Role
  name: pod-lister
  apiGroup: rbac.authorization.k8s.io
```
> Si vous travaillez dans un namespace autre que `default`, remplacez les trois `namespace: default` par votre namespace. Précision : le RoleBinding et le Role doivent vivre dans le même namespace (celui où les droits s'appliquent), mais le `subjects[].namespace` peut pointer vers un ServiceAccount situé dans un **autre** namespace (il est résolu correctement) — l'important est qu'il pointe vers le namespace où vit réellement le ServiceAccount ; un sujet pointant vers un SA inexistant n'accorde aucun droit.

## Tâche 3
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: sa-pod
spec:
  serviceAccountName: mon-serviceaccount
  containers:
  - name: busy
    image: busybox
    command: ["sleep", "3600"]
```
```bash
kubectl describe pod sa-pod | grep -A2 Mounts   # le token de mon-serviceaccount est monté
```

## Tâche 4
```yaml
spec:
  serviceAccountName: mon-serviceaccount
  automountServiceAccountToken: false
```
> ⚠️ `serviceAccountName` et `automountServiceAccountToken` sont immuables : supprimez et recréez le Pod (la modification via `apply`/`edit` est rejetée par l'API).
```bash
kubectl exec -it sa-pod -- ls /var/run/secrets/kubernetes.io/serviceaccount
# ls: /var/run/secrets/kubernetes.io/serviceaccount: No such file or directory
```

## Tâche 5
- Un ServiceAccount fournit une **identité aux processus s'exécutant dans un Pod**, permettant au Pod de communiquer et d'interagir avec l'API Kubernetes.
- Un ServiceAccount est destiné aux services/applications s'exécutant **à l'intérieur** du cluster, tandis qu'un utilisateur classique est destiné aux humains ou aux clients externes.
- Désactiver le ServiceAccount par défaut applique le **principe du moindre privilège** : le Pod ne peut pas appeler l'API Kubernetes avec des privilèges supérieurs au nécessaire.
