# W42: HorizontalPodAutoscaler (HPA) — Exercices

> Le HPA nécessite que le metrics-server soit installé (voir la mise en place du W41).

## Tâche 1 — Créer le deployment
Créez un deployment `webapp` dans le namespace `delta` avec l'image nginx et :

```yaml
resources:
  requests:
    cpu: "200m"
  limits:
    cpu: "500m"
```

## Tâche 2 — Vérifier l'état actuel
```bash
kubectl get deployment webapp -n delta
kubectl top pods -n delta
```

## Tâche 3 — Créer le HPA
À l'aide de `kubectl autoscale`, créez un HorizontalPodAutoscaler nommé `webapp-hpa` dans le namespace `delta` ciblant le Deployment `webapp` avec :

- Utilisation CPU cible : **50 %**
- Nombre minimum de réplicas : **2**
- Nombre maximum de réplicas : **8**

## Tâche 4 — Vérifier l'état du HPA
Confirmez que le HPA existe et peut lire les métriques — la colonne `TARGETS` de `kubectl get hpa` ne doit pas afficher `<unknown>` de façon permanente. Décrivez le HPA et identifiez le nombre actuel de réplicas souhaités ainsi que le message du dernier événement de scaling.

```bash
kubectl get hpa -n delta
kubectl describe hpa webapp-hpa -n delta
```

## Tâche 5 — Exporter le manifeste YAML
Sans supprimer le HPA existant, exportez le manifeste YAML de `webapp-hpa` vers `/tmp/webapp-hpa.yaml`. Le fichier doit être un manifeste Kubernetes valide et propre (supprimez les champs `creationTimestamp`, `resourceVersion`, `uid` et `status`).

## Tâche 6 — Mettre à jour la politique du HPA
Modifiez le `webapp-hpa` existant pour passer le nombre maximum de réplicas de **8 à 10** et l'utilisation CPU cible à **60 %**. Ne supprimez pas et ne recréez pas le HPA.

## Tâche 7 — Ajouter une fenêtre de stabilisation (comportement de downscale)
Patchez `webapp-hpa` dans le namespace `delta` pour définir une fenêtre de stabilisation de downscale de **120 secondes**.

## Tâche 8 — Critères de validation
```bash
# Le HPA existe
kubectl get hpa webapp-hpa -n delta
# Attendu : NAME=webapp-hpa, REFERENCE=Deployment/webapp, MINPODS=2, MAXPODS=8
# (état après la Tâche 3 ; après la Tâche 6, MAXPODS passe à 10)

# Le HPA peut lire les métriques
kubectl describe hpa webapp-hpa -n delta | grep -E "AbleToScale|ScalingActive"
# Attendu : AbleToScale=True, ScalingActive=True

# Le fichier YAML est valide
cat /tmp/webapp-hpa.yaml | grep -E "kind|name|minReplicas|maxReplicas|averageUtilization"

# Valeurs mises à jour
kubectl get hpa webapp-hpa -n delta -o jsonpath='{.spec.maxReplicas} {.spec.metrics[0].resource.target.averageUtilization}'
# Attendu : 10 60

# Fenêtre de stabilisation
kubectl get hpa webapp-hpa -n delta -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}'
# Attendu : 120
```
