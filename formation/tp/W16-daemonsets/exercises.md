# W16 : DaemonSets — Exercices

## Tâche 1 — Déployer un agent de monitoring
Créez un **DaemonSet** qui déploie un agent de monitoring écrivant le nom du nœud sur lequel il est déployé toutes les **5 secondes**.

- Image : `busybox`
- L'agent doit logger le nom du nœud (utilisez le champ de la Downward API `spec.nodeName` passé comme variable d'environnement).

## Tâche 2 — Vérifier
Après le déploiement, vérifiez que le DaemonSet a été déployé sur **chaque nœud** :

```bash
kubectl get pods -o wide
kubectl get daemonsets
```

## Tâche 3 — Questions
- Combien de Pods un DaemonSet crée-t-il ? Sur quels nœuds ?
- Que se passe-t-il lorsqu'un nouveau nœud rejoint le cluster ?
- Que se passe-t-il si vous mettez à l'échelle (scale) un DaemonSet avec `kubectl scale` ?
