# W36: JSONPath — Exercices

## Mise en place
Créez 4 deployments avec 4 images différentes et des nombres de réplicas différents dans le namespace `test-backup` :

```bash
kubectl create namespace test-backup
kubectl create deployment app1 --image=nginx:latest --replicas=2 -n test-backup
kubectl create deployment app2 --image=redis:alpine --replicas=3 -n test-backup
kubectl create deployment app3 --image=python:3.9 --replicas=4 -n test-backup   # sans commande, l'image python sort immédiatement (Exit 0) : sans impact sur les exercices jsonpath ; ajoutez `-- sleep 3600` si vous voulez des pods Running
kubectl create deployment app4 --image=busybox --replicas=1 -n test-backup -- sleep 3600
```

## Tâche 0
Affichez le **JSON complet** d'un objet Kubernetes (par exemple un deployment).

## Tâche 1
À l'aide de JSONPath, écrivez la commande kubectl permettant de trouver le nom du **premier pod** du namespace `test-backup`.

## Tâche 2
Listez **tous les noms de pods** du namespace `test-backup` à l'aide de JSONPath.

## Tâche 3 (bonus)
À l'aide de JSONPath :
- Listez toutes les images de conteneurs utilisées dans le namespace.
- Listez chaque nom de node et sa version Kubernetes, triés, sans en-têtes dupliqués (`custom-columns` ou `--sort-by` peuvent aider).
