# W45: Stratégie Blue-Green — Exercices

## Tâche 1 — Déployer les deux versions
Créez une configuration **blue-green** avec deux Deployments partageant un même Service :

- `nginx-blue` : image `nginx:1.22`, 3 réplicas, labels `app=nginx,version=blue`
- `nginx-green` : image `nginx:1.23`, 3 réplicas, labels `app=nginx,version=green`

## Tâche 2 — Créer le Service
Créez un Service nommé `nginx-service` qui route **uniquement** vers la version blue (`selector: app=nginx, version=blue`), port 80.

Vérifiez que tout le trafic va vers blue :
```bash
kubectl get endpoints nginx-service
```

## Tâche 3 — Basculer vers Green
Vérifiez que tout le trafic est servi par blue, puis basculez tout le trafic vers la version green avec un seul patch :

```bash
kubectl patch service nginx-service -p '{"spec":{"selector":{"app":"nginx","version":"green"}}}'
```

- Vérification : `kubectl get endpoints nginx-service` ne montre désormais que les Pods green.
- Interrogez le Service avec curl à répétition — chaque réponse doit venir de green.

## Tâche 4 — Rollback
Rebasculez vers blue avec la même méthode de patch (remettez `version` à `blue`).

## Questions
- Pourquoi une bascule blue-green est-elle instantanée et réversible sans risque ?
- Que deviennent les Pods blue pendant la phase green ?
