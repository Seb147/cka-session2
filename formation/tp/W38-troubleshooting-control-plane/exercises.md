# W38: Dépannage du control plane — Exercices

## Partie 1 — kube-scheduler en panne

1. Éditez `/etc/kubernetes/manifests/kube-scheduler.yaml` et remplacez la commande `kube-scheduler` par `kube_scheduler`.
2. Essayez de créer un pod :
```bash
kubectl run nginx --image=nginx
kubectl get pods -w
```
- Que se passe-t-il ? (Indice : le pod reste Pending — le scheduler ne peut pas assigner les pods aux nodes.)

## Partie 2 — kube-controller-manager en panne

1. Créez un deployment et vérifiez que tout est correct :
```bash
kubectl create deployment test --image=nginx --replicas 2
kubectl get pods
```
2. Éditez `/etc/kubernetes/manifests/kube-controller-manager.yaml` :
   remplacez `--kubeconfig=/etc/kubernetes/controller-manager.conf` par `--kubeconfig=/etc/kubernetes/controller-manager.config`.
3. Mettez le deployment à l'échelle :
```bash
kubectl scale deployment test --replicas=4
```
- Que se passe-t-il ? Pourquoi les pods supplémentaires n'apparaissent-ils jamais ? (Indice : le contrôleur ReplicaSet ne peut pas joindre l'API server.)

## Partie 3 — Certificat kube-apiserver en panne

1. Éditez `/etc/kubernetes/manifests/kube-apiserver.yaml` :
   remplacez `--tls-cert-file=/etc/kubernetes/pki/apiserver.crt` par `--tls-cert-file=/etc/kubernetes/pki/apiserver.crte`.
2. Exécutez `kubectl get pods` — quelle erreur apparaît ?
3. Investiguez avec :
```bash
sudo ctr -n k8s.io containers list | grep kube-apiserver
sudo crictl logs <container-id>
sudo journalctl -u kubelet -f
sudo crictl ps | grep etcd
sudo cat /var/log/pods/kube-system_kube-apiserver*/kube-apiserver/*.log | tail -n 50
```

## Partie 4 — Dépannage d'un node worker (worker1)

1. **Kubelet arrêté :** sur `worker1`, exécutez `service kubelet status` puis `service kubelet stop`.
   Depuis le master : `kubectl get nodes` — le node affiche `NotReady`.
   Redémarrez le kubelet sur `worker1` (`service kubelet start`) et revérifiez.

2. **Mauvais fichier CA du kubelet :** sur `worker1`, éditez `/var/lib/kubelet/config.yaml` et remplacez
   `clientCAFile: /etc/kubernetes/pki/ca.crt` par `clientCAFile: /etc/kubernetes/pki/cabc.crt`.
   Inspectez les logs :
```bash
sudo journalctl -u kubelet --no-pager | tail -50
```

3. **Mauvaise adresse de l'API server :** sur `worker1`, éditez `/etc/kubernetes/kubelet.conf` et remplacez
   `server: https://10.0.101.139:6443` par `server: https://10.0.101.139:6445`.
```bash
sudo journalctl -u kubelet --no-pager | grep -i kubelet.conf
```
   Restaurez tous les fichiers à la fin de l'exercice.
