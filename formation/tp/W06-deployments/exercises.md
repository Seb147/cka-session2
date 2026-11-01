# W06 : Deployments — Exercices

## Tâche 1 — Créer un Deployment (2 méthodes)
Créez un Deployment avec les propriétés suivantes, une fois **à partir d'un fichier** et une fois **en ligne de commande** :

- nom : `myfirstdeployment`
- image : `busybox`
- réplicas : `3`

Indice pour la méthode impérative (dry-run + redirection vers un fichier) :

```bash
kubectl create deployment myfirstdeployment --image=busybox --replicas=3 --dry-run=client -o yaml > my-first-deployment.yaml
```

## Tâche 2 — Inspecter
- Combien de Pods sont en cours d'exécution ? Pourquoi ?
- Listez le(s) ReplicaSet(s) sous-jacent(s) et leur révision.

## Tâche 3 — Supprimer un Pod
Supprimez l'un des Pods du Deployment. Que se passe-t-il ?

## Tâche 4 — Supprimer le Deployment
Supprimez le Deployment, puis vérifiez combien de Pods restent. Expliquez.
