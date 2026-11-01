# W41: PriorityClass — Solutions

## Mise en place
```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl edit deployment metrics-server -n kube-system   # appliquez les args montrés dans l'exercice
kubectl top nodes
```

## Tâche 1
```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: high-priority
value: 1000000
globalDefault: false
description: "This priority class should be used for critical pods only."
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: low-priority
value: 100
globalDefault: false
```

## Tâche 2
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: critical-app
spec:
  priorityClassName: high-priority
  containers:
  - name: nginx
    image: nginx
---
apiVersion: v1
kind: Pod
metadata:
  name: normal-app
spec:
  priorityClassName: low-priority
  containers:
  - name: nginx
    image: nginx
```

## Tâche 3
```bash
kubectl get priorityclass
kubectl get pod critical-app -o jsonpath='{.spec.priorityClassName}{"\n"}{.spec.priority}'
# high-priority
# 1000000
```

## Tâche 4
- **Préemption** : le scheduler évince des Pods en cours d'exécution de priorité inférieure pour libérer des ressources et placer le Pod de haute priorité en attente (les victimes sont supprimées et reprogrammées ailleurs).
- `preemptionPolicy: Never` fait que le Pod utilise sa priorité **uniquement pour l'ordre de scheduling** — il ne peut jamais évincer (préempter) d'autres Pods ; utile pour les tâches batch. ⚠️ Depuis Kubernetes 1.36 (vérifié rejeté sur 1.36.5 et 1.37), `preemptionPolicy` **ne peut plus être défini directement dans la spec du Pod** (rejeté à l'admission : « the string value of PreemptionPolicy (Never) must not be provided in pod spec ») ; définissez-le sur la **PriorityClass** (`kubectl create priorityclass low-priority --value=100 --preemption-policy=Never`), dont la valeur est propagée aux Pods qui l'utilisent. ⚠️ `preemptionPolicy` est **immuable** sur une PriorityClass existante : un `kubectl patch` échoue (`field is immutable`), il faut recréer la PriorityClass.
