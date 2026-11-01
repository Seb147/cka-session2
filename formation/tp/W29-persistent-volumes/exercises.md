# W29: PersistentVolumes — Exercices

## Tâche 1 — Créer un PersistentVolume
Créez un PV avec les spécifications suivantes :

- nom : `data`
- stockage : `150Mi`
- modes d'accès : `ReadWriteOnce`
- chemin : `/pv/data` (hostPath)
- politique de récupération : `Retain`

## Tâche 2 — Créer un PersistentVolumeClaim
Créez un PVC avec les spécifications suivantes :

- nom : `claim-data`
- stockage : `50Mi`
- modes d'accès : `ReadWriteMany`

Vérifiez l'état du PV et du PVC. Pourquoi le PVC n'est-il pas lié (bound) ?
(Indice de réponse : modes d'accès incompatibles.)

> Pensez à définir `storageClassName: ""` dans le PVC : sans cela, le plugin `DefaultStorageClass` injecte la storage class par défaut (ex. `local-path` sur k3s) et le PVC est provisionné dynamiquement au lieu de se lier au PV pré-créé.

## Tâche 3 — Corriger le mode d'accès
Mettez à jour le mode d'accès de la claim vers `ReadWriteOnce` pour qu'elle puisse se lier au PV. Supprimez et recréez le PVC.

```bash
kubectl get pv        # le statut devrait devenir Bound
kubectl get pvc
```

## Tâche 4 — Utiliser le PVC dans un Pod
Mettez à jour le Pod `pod-logger` du W28 pour remplacer son volume `hostPath` par le PVC `claim-data`.

## Questions
- Qu'est-ce que la **Reclaim Policy** (politique de récupération) ?
  *La politique de récupération définie sur un PersistentVolume détermine ce qu'il advient des données et du volume lui-même après sa libération par un PVC. Les options incluent « Retain » (conserver le PV et les données), « Delete » (supprimer le PV et les données) et « Recycle » (dépréciée).*
- Quelle est la différence entre `ReadWriteOnce`, `ReadOnlyMany` et `ReadWriteMany` ?
