# W40: PodDisruptionBudget — Exercices

## Tâche 1 — Déployer une charge de travail
Créez un Deployment nommé `webapp` avec **4 réplicas** (image `nginx`), labellisé `app=webapp`.

## Tâche 2 — Créer un PodDisruptionBudget
Créez un PDB nommé `webapp-pdb` sélectionnant les Pods `app=webapp` qui garantit **qu'au moins 3 réplicas restent disponibles** (`minAvailable: 3`).

## Tâche 3 — Tester les interruptions volontaires
- Drainez le nœud hébergeant l'un des Pods (ou évincez le Pod via l'API d'éviction) :

```bash
kubectl drain <node> --ignore-daemonsets
# ou : kubectl get pod -l app=webapp ; kubectl delete pod <pod-name> (éviction)
```
- Tentez d'évincer deux Pods en même temps : une seule éviction est autorisée à la fois — la seconde est rejetée jusqu'à ce qu'un Pod de remplacement devienne Ready.

## Tâche 4 — Vérifier
```bash
kubectl get pdb webapp-pdb
# ALLOWED DISRUPTIONS indique combien de Pods peuvent encore être évincés
kubectl describe pdb webapp-pdb
```

## Tâche 5 — Questions
- Contre quels types d'interruptions un PDB protège-t-il ? (volontaires vs involontaires)
- Quelle est la différence entre `minAvailable` et `maxUnavailable` ?
- Un PDB empêche-t-il `kubectl delete pod` ?
