# W37: Dépannage d'applications — Exercices

> Une application défaillante s'exécute dans le namespace `troubleshooting-exercise`. Trouvez et corrigez le(s) problème(s) en utilisant uniquement les outils ci-dessous.

## Tâche 1 — Décrire les pods
```bash
kubectl describe pod -n troubleshooting-exercise
```
Cherchez : erreurs de récupération d'image, échecs de probes, avertissements dans les événements.

## Tâche 2 — Lire les logs de l'application
```bash
kubectl logs -n troubleshooting-exercise -l app=myapp
kubectl logs -n troubleshooting-exercise -l app=myapp --previous
```

## Tâche 3 — Inspecter l'intérieur du conteneur
```bash
kubectl exec -it -n troubleshooting-exercise <pod-name> -- /bin/sh
```
Vérifiez les variables d'environnement, les fichiers, la résolution DNS.

## Tâche 4 — Vérifier le Service
```bash
kubectl get svc -n troubleshooting-exercise
kubectl get endpoints -n troubleshooting-exercise
```
Les endpoints correspondent-ils à un pod prêt ? `port` et `targetPort` sont-ils cohérents ?

## Tâche 5 — Vérifier les secrets
```bash
kubectl get secrets -n troubleshooting-exercise
```
Les clés attendues par l'application sont-elles réellement présentes dans le secret (par exemple une mauvaise clé `secretKeyRef` provoque `CreateContainerConfigError`) ?

## Livrable
Notez chaque problème rencontré, la commande qui l'a révélé et la correction appliquée.
