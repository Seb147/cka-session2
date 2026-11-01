# W12 : Taints and Tolerations — Exercices

## Tâche 1 — Appliquer un taint à un nœud
Appliquez un taint au nœud `node1` en ligne de commande afin qu'aucun Pod sans toleration correspondante ne puisse y être placé :

```bash
kubectl taint nodes node1 key=value:NoSchedule
```

- Vérifiez avec `kubectl describe node node1` (cherchez le champ `Taints`).
- Vérifiez où s'exécutent les Pods : `kubectl get pods -o wide`. Que constatez-vous pour les nouveaux Pods ?

## Tâche 2 — Placer un Pod sur le nœud tainted
Créez un Pod nommé `mytoleratedpod` (image `nginx`) avec une **toleration** correspondant au taint `key=value:NoSchedule`, et forcez-le sur `node1` (à l'aide de `nodeSelector` ou `nodeName`).

- Vérifiez : `kubectl describe pod mytoleratedpod -o wide`

## Tâche 3 — Questions
- Quels sont les trois effets possibles d'un taint ? (`NoSchedule`, `PreferNoSchedule`, `NoExecute`)
- Que se passe-t-il pour les Pods en cours d'exécution lorsqu'un taint `NoExecute` est ajouté ?
