# W19 : Mise à niveau du cluster — Exercices

> Ces exercices s'exécutent sur un cluster kubeadm. Ne mettez jamais à niveau plus d'une version mineure à la fois.

## Tâche 1 — Inspecter le cluster
- Vérifiez les versions actuelles des composants du control plane :
```bash
kubectl get nodes -o wide
kubectl version
```
- Vérifiez la santé d'etcd du cluster et les Pods actuels dans `kube-system`.

## Tâche 2 — Mettre à niveau le control plane
Mettez à niveau le control plane de `v1.27.x` vers `v1.28.x` (adaptez les versions) :

1. Drainez le nœud control-plane :
```bash
kubectl drain <control-plane-node> --ignore-daemonsets
```
2. Sur le nœud control-plane, mettez à niveau `kubeadm` :
```bash
apt-get install -y kubeadm=1.28.0-1.1
kubeadm version
```
3. Exécutez le plan de mise à niveau, puis appliquez-le :
```bash
kubeadm upgrade plan
kubeadm upgrade apply v1.28.0
```
4. Mettez à niveau `kubelet` et `kubectl` :
```bash
apt-get install -y kubelet=1.28.0-1.1 kubectl=1.28.0-1.1
```
5. Redémarrez le kubelet et débloquez le nœud (uncordon) :
```bash
systemctl daemon-reload
systemctl restart kubelet
kubectl uncordon <control-plane-node>
```

## Tâche 3 — Mettre à niveau un nœud worker
Depuis le control plane : `kubectl drain worker1 --ignore-daemonsets`.
Sur `worker1` : mettez à niveau `kubeadm`, puis `kubeadm upgrade node`, puis `kubelet` + redémarrage, puis `uncordon` depuis le control plane.

## Tâche 4 — Questions
- Quel composant doit être mis à niveau en premier : `kubeadm`, `kubelet` ou `kubectl` ?
- Pourquoi utilise-t-on `kubectl drain` avant de mettre à niveau un nœud ?
