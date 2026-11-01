# W15 : Labels, Selectors & Annotations — Solutions

## Tâche 1
```bash
kubectl run mypod --image=nginx --restart=Never --labels=app=web,env=development
```

## Tâche 2
```bash
kubectl get pods -l app=web
```

## Tâche 3
```bash
kubectl label pods mypod env=production --overwrite
kubectl get pods -l env=production
```
(`--overwrite` est nécessaire car le label existe déjà.)

## Tâche 4
```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: nginx-rs-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: nginx
      environment: production
  template:
    metadata:
      labels:
        app: nginx
        environment: production
    spec:
      containers:
      - name: nginx
        image: nginx
```

## Tâche 5
```bash
kubectl annotate pod mypod description="Training pod"
kubectl describe pod mypod     # Section Annotations
```

## Tâche 6
- Les labels sont des **paires clé/valeur identifiantes** utilisées pour sélectionner et regrouper des objets (selectors, correspondance des Services, etc.). Les annotations sont des **métadonnées non identifiantes** (descriptions, configuration d'outils, horodatages) — jamais utilisées pour la sélection.
- Le serveur API rejette le manifeste : le `selector` du ReplicaSet doit correspondre aux labels du template de Pod, sinon la création échoue avec une erreur de validation.
