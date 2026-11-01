# W30: StorageClass — Exercices

**Objectif : créer une StorageClass, un PersistentVolume, un PersistentVolumeClaim, puis déployer un Pod qui utilise ce PVC.**

## Tâche 1 — Créer une StorageClass
- Nom : `meteo-sc`
- Provisioner : `k8s.io/minikube-hostpath`

## Tâche 2 — Créer un PersistentVolume
- Nom : `meteo-pv`
- Taille : `1Gi`
- StorageClass : `meteo-sc`

## Tâche 3 — Créer un PersistentVolumeClaim
- Nom : `meteo-pvc`
- Taille : `500Mi`
- StorageClass : `meteo-sc`

## Tâche 4 — Créer un Pod
- Nom : `meteo-app`
- Image : `nginx`
- Montez le PVC dans le Pod au chemin : `/usr/share/nginx/html`

## Tâche 5 — Vérification
```bash
kubectl get storageclass
kubectl get pv,pvc
kubectl describe pod meteo-app
```

## Questions
- Qu'est-ce qu'une StorageClass permet qu'un simple PV ne permet pas (provisionnement dynamique) ?
- Que change `volumeBindingMode: WaitForFirstConsumer` ?
