# W43: VerticalPodAutoscaler (VPA) — Solutions

## Mise en place
```bash
git clone https://github.com/kubernetes/autoscaler.git
cd autoscaler/vertical-pod-autoscaler
./hack/vpa-up.sh
kubectl get pods -n kube-system | grep vpa
```

## Tâche 1
```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: vpa-api-backend
  namespace: bravo
spec:
  targetRef:
    apiVersion: "apps/v1"
    kind: Deployment
    name: api-backend
  updatePolicy:
    updateMode: "Off"
  resourcePolicy:
    containerPolicies:
    - containerName: api-backend
      minAllowed:
        cpu: 100m
        memory: 128Mi
      maxAllowed:
        cpu: 500m
        memory: 1Gi
```

## Tâche 2
Les commandes jsonpath renvoient, pour le conteneur `api-backend` :
- `lowerBound` / `upperBound` : les ressources minimum/maximum dont le conteneur peut avoir besoin.
- `target` : la requête recommandée, **plafonnée** par la resourcePolicy (`minAllowed`/`maxAllowed`).
- `uncappedTarget` : la recommandation brute **sans** application des bornes de la politique — la comparaison des deux montre si la politique a restreint la recommandation.

## Tâche 3
```bash
kubectl patch vpa vpa-api-backend -n bravo --type='merge' \
  -p '{"spec":{"updatePolicy":{"updateMode":"Auto"}}}'
```
Ou modifiez `updateMode: "Off"` → `updateMode: "Auto"` dans le YAML puis `kubectl apply -f vpa-api-backend-auto.yaml`.

## Tâche 4
En mode `Auto`, le **VPA Updater** évince les Pods dont les requests s'écartent trop de la recommandation ; le ReplicaSet les recrée avec les requests recommandées :

> ⚠️ Vérifié en pratique (VPA 1.8.1, k8s 1.37) : l'Updater **refuse d'évincer** si le Deployment a moins de réplicas que son `minReplicas` (log « Too few replicas ») — passez le Deployment à au moins 2 réplicas pour observer l'éviction. De plus, le mode `Auto` est déprécié dans VPA 1.8.x (warning : préférer `Recreate`/`InPlaceOrRecreate`/`Initial`).

```bash
kubectl get pods -n bravo -o wide     # l'AGE des Pods est neuf
kubectl get pod <new-pod> -n bravo -o jsonpath='{.spec.containers[0].resources}'
# les requests reflètent désormais la cible du VPA, bornée au min/max de la resourcePolicy
```
(Avec `updateMode: "Initial"`, la recommandation ne s'appliquerait qu'aux Pods **nouvellement créés**, sans évincer les Pods en cours d'exécution.)
