# W46: Stratégie Canary — Exercices

## Tâche 1 — Comprendre le mécanisme
Le Service route le trafic vers **tous** les Pods ayant `app: nginx`, quelle que soit leur version. La proportion de trafic dépend donc du **nombre de Pods** par version.

Exemple :
- 4 Pods `nginx:1.22` (stable)
- 1 Pod `nginx:1.23` (canary)
- → environ **20 %** du trafic va vers le canary.

## Tâche 2 — Construire la configuration
- `nginx-stable` : image `nginx:1.22`, **4 réplicas**, labels `app=nginx,version=stable`
- `nginx-canary` : image `nginx:1.23`, **1 réplica**, labels `app=nginx,version=canary`
- Service `nginx-service` sélectionnant uniquement `app: nginx` (sans sélecteur de version), port 80.

## Tâche 3 — Observer la répartition
Envoyez quelques requêtes et observez quelle version répond (par exemple avec curl en boucle, ou en déployant une réponse indiquant sa version). Environ 1 requête sur 5 atteint le canary.

## Tâche 4 — Promouvoir le canary
Si les tests du canary passent ➝ augmentez le canary et retirez le stable :

```bash
kubectl scale deployment nginx-canary --replicas=4
kubectl scale deployment nginx-stable --replicas=0   # ou supprimez-le
```
Sinon ➝ supprimez le canary :

```bash
kubectl delete deployment nginx-canary
```

## Questions
- Quelle est la principale limite de la répartition du trafic canary basée sur le nombre de Pods ?
- Comment les solutions au niveau de l'ingress (routage pondéré) l'améliorent-elles ?
