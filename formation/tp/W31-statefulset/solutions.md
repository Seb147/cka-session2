# W31: StatefulSet — Solutions

## Tâche 1
```yaml
apiVersion: v1
kind: Service
metadata:
  name: mongodb-service
spec:
  clusterIP: None
  selector:
    app: mongodb
  ports:
  - port: 27017
```

## Tâche 2
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: mongodb
spec:
  serviceName: mongodb-service
  replicas: 3
  selector:
    matchLabels:
      app: mongodb
  template:
    metadata:
      labels:
        app: mongodb
    spec:
      containers:
      - name: mongo
        image: mongo
        ports:
        - containerPort: 27017
        volumeMounts:
        - name: data
          mountPath: /data/db
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 1Gi
      storageClassName: gp2   # sur EKS, explicitez le StorageClass : un PVC sans storageClassName reste Pending si le plugin DefaultStorageClass n'injecte pas de valeur (constaté sur ce cluster). Sur minikube/k3s, utilisez "standard" ou local-path selon le cluster ; sur k3s récent DefaultStorageClass injecte local-path automatiquement, la ligne y est donc facultative.
```

## Tâche 3
```bash
kubectl get statefulsets
kubectl get pods -w
# mongodb-0 -> Running et Ready, puis mongodb-1, puis mongodb-2 (création ordonnée)
kubectl get pvc   # data-mongodb-0, data-mongodb-1, data-mongodb-2
```

## Tâche 4
```bash
kubectl delete pod mongodb-1
```
Seul `mongodb-1` est recréé (avec le même nom et le même PVC) ; les autres Pods ne sont pas touchés — remplacement ordonné et préservant l'identité.

## Questions
- Un StatefulSet fournit des **identités stables** (noms prévisibles mongodb-0..N, identités réseau stables via le Service headless) et un **stockage dédié stable** (des PVC par réplique qui survivent aux redémarrages des Pods), plus un déploiement/scaling/mises à jour glissantes ordonnés et contrôlés. Les Pods d'un Deployment sont interchangeables et sans état.
- Le Service headless (`clusterIP: None`) donne à chaque Pod un **nom DNS stable** (`mongodb-0.mongodb-service.<namespace>.svc.cluster.local`, ex. `.default.` si le StatefulSet est dans `default`) au lieu de répartir la charge via une seule IP virtuelle.
