# W29: PersistentVolumes — Solutions

## Tâche 1
```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: data
spec:
  capacity:
    storage: 150Mi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: /pv/data
```

## Tâche 2
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: claim-data
spec:
  accessModes:
  - ReadWriteMany
  storageClassName: ""   # désactive la DefaultStorageClass : lie le PV pré-créé au lieu de provisionner dynamiquement
  resources:
    requests:
      storage: 50Mi
```
```bash
kubectl get pv    # data : Available
kubectl get pvc   # claim-data : Pending
```
Le PVC reste Pending car son mode d'accès (`ReadWriteMany`) ne correspond pas à celui du PV (`ReadWriteOnce`) ; la liaison exige des modes d'accès compatibles (et une capacité suffisante).
> Important : sans `storageClassName: ""`, le plugin d'admission `DefaultStorageClass` injecte la storage class par défaut du cluster (ex. `local-path` sur k3s) et le PVC est provisionné **dynamiquement** au lieu de se lier au PV pré-créé — la démonstration attendue ne fonctionne plus.

## Tâche 3
```bash
kubectl delete pvc claim-data
```
```yaml
spec:
  accessModes:
  - ReadWriteOnce
  storageClassName: ""
```
```bash
kubectl apply -f claim-data.yaml
kubectl get pv   # data : Bound (à claim-data)
kubectl get pvc  # claim-data : Bound
```

## Tâche 4
```yaml
  volumes:
  - name: log-volume
    persistentVolumeClaim:
      claimName: claim-data
```
(Laissez la section `volumeMounts` inchangée.)

## Questions
- Voir l'énoncé de l'exercice pour l'explication de la Reclaim Policy. Après la suppression du PVC, un PV en `Retain` reste à l'état `Released` et doit être nettoyé puis recyclé manuellement ; un PV en `Delete` est supprimé avec son stockage.
- `ReadWriteOnce` : monté en lecture-écriture par un **seul nœud**. `ReadOnlyMany` : en lecture seule par **plusieurs nœuds**. `ReadWriteMany` : en lecture-écriture par **plusieurs nœuds**. (`ReadWriteOncePod` existe depuis la v1.22 : un seul Pod.)
