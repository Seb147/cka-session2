# W31: StatefulSet — Exercices

## Tâche 1 — Créer le Service headless
Créez un fichier `mongodb-service.yaml` définissant un Service **headless** pour le StatefulSet :

- nom : `mongodb-service`
- `clusterIP: None`
- selector : `app: mongodb`
- port 27017

## Tâche 2 — Créer le StatefulSet
Créez un fichier `mongodb-statefulset.yaml` :

- nom : `mongodb`
- image : `mongo`
- replicas : 3
- serviceName : `mongodb-service`
- un PersistentVolumeClaim par réplique (volumeClaimTemplates), 1Gi, avec `storageClassName: local-path` (provisionnement dynamique du local-path provisioner embarqué de k3s)

## Tâche 3 — Vérification
```bash
kubectl get statefulsets
kubectl get pods -w      # mongodb-0 créé en premier, puis mongodb-1, puis mongodb-2
kubectl get pvc
```

## Tâche 4 — Comportement d'ordonnancement
Supprimez l'un des Pods. Que se passe-t-il ? Tous les Pods redémarrent-ils en même temps ?

## Questions
- Quelles garanties un StatefulSet fournit-il qu'un Deployment ne fournit pas ?
- Quel est le rôle du Service headless ?
