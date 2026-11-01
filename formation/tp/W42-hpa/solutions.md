# W42: HorizontalPodAutoscaler (HPA) — Solutions

## Tâche 1
```bash
kubectl create namespace delta
kubectl create deployment webapp -n delta --image=nginx --replicas=1
kubectl set resources deployment/webapp -n delta \
  --requests=cpu=200m --limits=cpu=500m
```

## Tâche 2
```bash
kubectl get deployment webapp -n delta
kubectl top pods -n delta
```

## Tâche 3
```bash
kubectl autoscale deployment webapp \
  --cpu-percent=50 \
  --min=2 \
  --max=8 \
  -n delta \
  --name=webapp-hpa
```
> Note : le flag `--cpu-percent` est déprécié (préférer la cible `--cpu` en % depuis kubectl 1.34) mais fonctionne encore : `kubectl autoscale deployment webapp -n delta --name=webapp-hpa --cpu=50% --min=2 --max=8`.

## Tâche 4
```bash
kubectl get hpa -n delta
# NAME         REFERENCE           TARGETS   MINPODS   MAXPODS   REPLICAS
# webapp-hpa   Deployment/webapp   0%/50%    2         8         2
kubectl describe hpa webapp-hpa -n delta
# Conditions : AbleToScale=True, ScalingActive=True
```
Un `<unknown>` permanent dans TARGETS signifie que le metrics-server n'est pas joignable.

## Tâche 5
```bash
kubectl get hpa webapp-hpa -n delta -o yaml > /tmp/webapp-hpa.yaml
```
Éditez ensuite `/tmp/webapp-hpa.yaml` : supprimez `metadata.creationTimestamp`, `metadata.resourceVersion`, `metadata.uid`, `metadata.annotations["kubectl.kubernetes.io/last-applied-configuration"]` (facultatif) et tout le bloc `status:`.

## Tâche 6
```bash
kubectl edit hpa webapp-hpa -n delta      # maxReplicas: 10, averageUtilization: 60
# ou :
kubectl patch hpa webapp-hpa -n delta \
  --type='json' \
  -p='[
    {"op":"replace","path":"/spec/maxReplicas","value":10},
    {"op":"replace","path":"/spec/metrics/0/resource/target/averageUtilization","value":60}
  ]'
```

## Tâche 7
```bash
kubectl patch hpa webapp-hpa -n delta \
  --type='merge' \
  -p='{
    "spec": {
      "behavior": {
        "scaleDown": {
          "stabilizationWindowSeconds": 120
        }
      }
    }
  }'
```

## Tâche 8
Toutes les commandes de validation de l'exercice doivent renvoyer les valeurs attendues (maxReplicas `10`, cible `60`, fenêtre de stabilisation `120`).
