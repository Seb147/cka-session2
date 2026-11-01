# W30: StorageClass — Solutions

## Tâche 1
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: meteo-sc
provisioner: k8s.io/minikube-hostpath
```

## Tâche 2
```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: meteo-pv
spec:
  capacity:
    storage: 1Gi
  accessModes:
  - ReadWriteOnce
  storageClassName: meteo-sc
  hostPath:
    path: /pv/meteo
```

## Tâche 3
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: meteo-pvc
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: meteo-sc
  resources:
    requests:
      storage: 500Mi
```

## Tâche 4
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: meteo-app
spec:
  containers:
  - name: nginx
    image: nginx
    volumeMounts:
    - name: meteo-storage
      mountPath: /usr/share/nginx/html
  volumes:
  - name: meteo-storage
    persistentVolumeClaim:
      claimName: meteo-pvc
```

## Tâche 5
```bash
kubectl get storageclass          # meteo-sc (défaut : non)
kubectl get pv,pvc                # meteo-pv et meteo-pvc tous deux Bound (liaison statique, PV pré-créé : fonctionne sur tout cluster ; sur EKS le provisioner minikube-hostpath n'existe pas, mais le provisionnement dynamique n'est pas sollicité ici)
kubectl describe pod meteo-app    # Volumes : meteo-storage -> PersistentVolumeClaim
```

## Questions
- Une StorageClass permet le **provisionnement dynamique** : quand un PVC référence une StorageClass, le provisioner crée le volume automatiquement, sans pré-créer les PV à la main. Elle porte aussi des paramètres (type de disque, fsType, politique de récupération…).
- `WaitForFirstConsumer` retarde la liaison/le provisionnement jusqu'à ce qu'un Pod utilisant le PVC soit ordonnancé, afin que le volume soit créé dans la bonne topologie/zone (et avec hostPath, sur le bon nœud). La valeur par défaut est `Immediate`.
