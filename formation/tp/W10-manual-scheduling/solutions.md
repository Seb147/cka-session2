# W10 : Ordonnancement manuel — Solutions

> ⚠️ `worker1` est un placeholder : utilisez le nom réel d'un nœud de votre cluster (`kubectl get nodes`, ex. `ip-10-0-1-217.eu-west-3.compute.internal` sur EKS).

## Tâche 1
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: manual-pod
spec:
  nodeName: worker1
  containers:
  - name: nginx
    image: nginx
```
```bash
kubectl apply -f manual-pod.yaml
```
Remarque : définir `nodeName` à la création contourne entièrement le scheduler — le kubelet de `worker1` exécute le Pod directement. (Il n'est pas possible de modifier `nodeName` sur un Pod existant via `kubectl edit`/`kubectl replace` ; il faut supprimer et recréer le Pod, ou le lier au nœud avec l'API bind.)

## Tâche 2
```bash
kubectl get pod manual-pod -o wide   # NODE = worker1
kubectl get pod manual-pod -o yaml | grep nodeName
```

## Tâche 3
`nodeName` affecte le Pod **directement à un nœud sans consulter le scheduler** — aucune vérification de taints, de ressources, d'affinité, etc. n'est effectuée. Un `nodeSelector` est une **contrainte pour le scheduler** : le Pod passe quand même par le scheduler par défaut, qui filtre les nœuds selon le label fourni.
