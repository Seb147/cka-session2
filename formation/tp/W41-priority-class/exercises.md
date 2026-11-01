# W41: PriorityClass — Exercices

## Mise en place — Installer le metrics-server
```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl edit deployment metrics-server -n kube-system
```
Ajoutez les args/ports/probes suivants au conteneur metrics-server :

```yaml
spec:
  containers:
  - name: metrics-server
    args:
    - --cert-dir=/tmp
    - --secure-port=4443
    - --kubelet-insecure-tls
    - --kubelet-preferred-address-types=InternalIP,ExternalIP,Hostname
    - --metric-resolution=15s
    ports:
    - name: https
      containerPort: 4443
      protocol: TCP
    livenessProbe:
      httpGet:
        path: /livez
        port: 4443
        scheme: HTTPS
    readinessProbe:
      httpGet:
        path: /readyz
        port: 4443
        scheme: HTTPS
```
Vérification : `kubectl top nodes`

## Tâche 1 — Créer une PriorityClass
Créez une PriorityClass nommée `high-priority` avec :

- value : `1000000`
- `globalDefault: false`
- description : "This priority class should be used for critical pods only."

Créez une autre PriorityClass `low-priority` avec la valeur `100`.

## Tâche 2 — Utiliser la PriorityClass
Créez deux Pods `critical-app` et `normal-app` (image `nginx`) utilisant respectivement `high-priority` et `low-priority`.

## Tâche 3 — Vérifier
```bash
kubectl get priorityclass
kubectl get pod critical-app -o jsonpath='{.spec.priorityClassName}{"\n"}{.spec.priority}'
```

## Tâche 4 — Questions
- Que se passe-t-il pour un Pod de faible priorité lorsque le cluster manque de ressources et qu'un Pod de haute priorité est en attente (pending) ?
- Que change `preemptionPolicy: Never` ?
