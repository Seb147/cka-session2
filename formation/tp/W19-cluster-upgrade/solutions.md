# W19 : Mise à niveau du cluster — Solutions

> ⚠️ **Environnement** : ce TP suppose un cluster **kubeadm** auto-géré. Sur un cluster **EKS**, la mise à niveau du plan de contrôle et des nœuds se fait via l'API/console AWS (`eksctl upgrade cluster`, mise à jour des groupes de nœuds gérés) ; les commandes kubeadm/apt ci-dessous ne sont pas applicables (vérifié sur ce cluster : aucune commande d'upgrade ne s'exécute, seul le Tâche 1 inspection est possible). Sur **k3s**, la mise à niveau passe par le script d'installation (`curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION=vX.Y.Z+k3s1 sh -`), pas par kubeadm.

## Tâche 1
```bash
kubectl get nodes -o wide
kubectl version
kubectl get pods -n kube-system
kubectl -n kube-system get pod etcd-<control-plane> -o yaml | grep image
```

## Tâche 2
```bash
kubectl drain <control-plane-node> --ignore-daemonsets
# sur le nœud control-plane :
apt-get install -y kubeadm=1.28.0-1.1
kubeadm upgrade plan
kubeadm upgrade apply v1.28.0
apt-get install -y kubelet=1.28.0-1.1 kubectl=1.28.0-1.1
systemctl daemon-reload
systemctl restart kubelet
kubectl uncordon <control-plane-node>
kubectl get nodes    # version mise à jour
```

## Tâche 3
Control plane :
```bash
kubectl drain worker1 --ignore-daemonsets
```
Sur `worker1` :
```bash
apt-get install -y kubeadm=1.28.0-1.1
kubeadm upgrade node
apt-get install -y kubelet=1.28.0-1.1
systemctl daemon-reload
systemctl restart kubelet
```
Control plane :
```bash
kubectl uncordon worker1
```

## Tâche 4
- `kubeadm` en premier : il orchestre la mise à niveau du control plane et génère les manifestes. Puis `kubelet`/`kubectl` sur chaque nœud.
- `kubectl drain` évince proprement tous les Pods du nœud (en respectant les PodDisruptionBudgets, en ignorant les Pods des DaemonSets) afin que les workloads soient reprogrammés ailleurs pendant la mise à niveau du nœud, et marque le nœud non ordonnançable (`cordon`).
