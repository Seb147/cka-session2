# W06 : Deployments — Solutions

## Tâche 1
Déclarative (fichier) :
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myfirstdeployment
spec:
  replicas: 3
  selector:
    matchLabels:
      app: busybox
  template:
    metadata:
      labels:
        app: busybox
    spec:
      containers:
      - name: busybox
        image: busybox
        command: ["sleep", "3600"]
```
```bash
kubectl apply -f my-first-deployment.yaml
```

Impérative (commande) :
```bash
kubectl create deployment myfirstdeployment --image=busybox --replicas=3 --dry-run=client -o yaml > my-first-deployment.yaml
kubectl apply -f my-first-deployment.yaml
```
(`--dry-run=client -o yaml` génère le manifest sans toucher au cluster.)
> Attention : un Deployment impératif avec `--image=busybox` sans `command` produit des Pods qui se terminent immédiatement (`busybox` sans commande quitte avec le code 0) et redémarrent en boucle. Ajoutez une commande persistante (`sleep 3600`) dans le template, ou vérifiez le résultat avec la version déclarative ci-dessus qui l'inclut. À noter aussi : appliquer ensuite le YAML déclaratif après le `create` impératif échoue (`spec.selector: field is immutable`) car les selectors générés diffèrent — supprimez d'abord le Deployment.

## Tâche 2
```bash
kubectl get pods            # 3 Pods
kubectl get rs              # un ReplicaSet owned par le Deployment
kubectl rollout history deployment/myfirstdeployment
```
Il y a 3 Pods car `replicas: 3` dans la spec du Deployment — le Deployment crée un ReplicaSet qui crée 3 Pods.

## Tâche 3
```bash
kubectl delete pod <nom-du-pod>
```
Le ReplicaSet du Deployment crée immédiatement un Pod de remplacement, si bien que le nombre reste à 3 — auto-réparation (self-healing).

## Tâche 4
```bash
kubectl delete deployment myfirstdeployment
kubectl get pods            # 0
```
La suppression du Deployment supprime son(ses) ReplicaSet(s), qui suppriment à leur tour tous leurs Pods.
