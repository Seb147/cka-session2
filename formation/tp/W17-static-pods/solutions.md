# W17 : Static Pods — Solutions

> ⚠️ **Environnement** : ce TP nécessite un accès SSH au nœud et un kubelet configurable (`--pod-manifest-path`). Sur un cluster **EKS géré** (nœuds et plan de contrôle gérés par AWS, pas d'accès SSH), il n'est pas exécutable tel quel ; la solution ci-dessous reste valable pour un cluster kubeadm. Sur **k3s**, le répertoire de manifests du kubelet (`/var/lib/rancher/k3s/agent/pod-manifests`) est également réservé à root — même limite.

## Tâche 1
Sur `Worker2` :
```bash
ssh worker2
cat > /etc/kubernetes/manifests/static-web.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: static-web-nginx
  labels:
    app: static-web
spec:
  containers:
  - name: web
    image: nginx
EOF
```
Le kubelet surveille le répertoire et démarre le Pod en quelques secondes — sans intervention de kubectl.

## Tâche 2
```bash
kubectl get pods    # static-web-nginx-worker2 (objet miroir en lecture seule créé par le kubelet)
kubectl get pods -o wide   # NODE = worker2
```

## Tâche 3
- `kubectl delete pod static-web-nginx-worker2` — le kubelet le recrée immédiatement, car le manifeste existe toujours dans le répertoire surveillé.
- Suppression de `/etc/kubernetes/manifests/static-web.yaml` — le kubelet termine le Pod et il disparaît.

## Tâche 4
- Les static pods sont gérés **directement par le kubelet**, pas par le kube-scheduler (aucune décision d'ordonnancement n'est prise) et pas par le serveur API.
- Ils ne peuvent pas être gérés par des Deployments/ReplicaSets ou tout autre contrôleur ; la seule source de vérité est le fichier de manifeste sur le nœud. Le serveur API n'affiche qu'une copie en lecture seule (suffixée du nom du nœud).
