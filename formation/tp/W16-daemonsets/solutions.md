# W16 : DaemonSets — Solutions

## Tâche 1
```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: monitoring-agent
spec:
  selector:
    matchLabels:
      app: monitoring-agent
  template:
    metadata:
      labels:
        app: monitoring-agent
    spec:
      containers:
      - name: agent
        image: busybox
        env:
        - name: NODE_NAME
          valueFrom:
            fieldRef:
              fieldPath: spec.nodeName
        command:
        - sh
        - -c
        - 'while true; do echo "Running on node: $NODE_NAME"; sleep 5; done'
```

## Tâche 2
```bash
kubectl get daemonsets
kubectl get pods -o wide    # un Pod par nœud, chacun nommé monitoring-agent-xxxxx
kubectl logs -l app=monitoring-agent --prefix   # affiche le nom du nœud toutes les 5 s
```

## Tâche 3
- Un DaemonSet crée **exactement un Pod par nœud** (par défaut, sur tous les nœuds ; cela peut être restreint avec `nodeSelector`/`tolerations`).
- Lorsqu'un nouveau nœud rejoint le cluster, le DaemonSet y ajoute automatiquement un nouveau Pod ; lorsqu'un nœud est retiré, son Pod est ramassé par le garbage collector.
- La mise à l'échelle n'est pas possible : `kubectl scale ds ...` échoue (`the server could not find the requested resource` : un DaemonSet n'a pas de champ `replicas`) ; son nombre de réplicas suit le nombre de nœuds.
