# W43: VerticalPodAutoscaler (VPA) — Exercices

## Mise en place — Installer le VPA

```bash
# Cloner le dépôt autoscaler
git clone https://github.com/kubernetes/autoscaler.git
cd autoscaler/vertical-pod-autoscaler

# Tout installer (CRDs + RBAC + composants)
./hack/vpa-up.sh

# Vérifier les 3 Pods du VPA
kubectl get pods -n kube-system | grep vpa
# vpa-admission-controller, vpa-recommender, vpa-updater
```

## Tâche 1 — Créer l'objet VPA
Créez un objet VerticalPodAutoscaler nommé `vpa-api-backend` dans le namespace `bravo` :

- mode de mise à jour : `Off` (recommandations uniquement, aucune modification des Pods)
- resource policy sur le conteneur `api-backend` :
  - minimum autorisé : `cpu: 100m`, `memory: 128Mi`
  - maximum autorisé : `cpu: 500m`, `memory: 1Gi`

(Un deployment nommé `api-backend` avec un conteneur `api-backend` doit exister dans `bravo` pour que des recommandations soient générées.)

## Tâche 2 — Examiner les recommandations du VPA
```bash
# Afficher tout le bloc status
kubectl get vpa vpa-api-backend -n bravo -o yaml | sed -n '/status:/,$p'

# Extraire lowerBound
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].lowerBound}'

# Extraire target
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].target}'

# Extraire upperBound
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].upperBound}'

# Extraire uncappedTarget
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].uncappedTarget}'
```
Quelle est la différence entre `target` et `uncappedTarget` ?

## Tâche 3 — Passer le VPA en mode Auto
Mettez à jour **uniquement** le `updateMode` en `Auto` (ne modifiez pas le `resourcePolicy`) :

```bash
# Option A — patch :
kubectl patch vpa vpa-api-backend -n bravo --type='merge' -p '{"spec":{"updatePolicy":{"updateMode":"Auto"}}}'
# Option B — éditez le manifeste puis :
kubectl apply -f vpa-api-backend-auto.yaml
```

## Tâche 4 — Vérifier le redémarrage des Pods et les nouvelles valeurs de ressources
Après le passage en mode Auto, vérifiez que :
- Les Pods du Deployment `api-backend` ont été **redémarrés** (âge des Pods neuf).
- Les nouveaux Pods s'exécutent avec des **resource requests mis à jour** reflétant la recommandation du VPA :
```bash
kubectl get pods -n bravo -o wide
kubectl get pod <new-pod> -n bravo -o jsonpath='{.spec.containers[0].resources}'
```
