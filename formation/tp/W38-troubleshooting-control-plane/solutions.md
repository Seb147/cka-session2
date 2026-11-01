# W38: Dépannage du control plane — Solutions

> ⚠️ **Environnement** : ce TP nécessite d'éditer les manifests de static pods du plan de contrôle et de se connecter aux nœuds (SSH). Sur un cluster **EKS géré** (plan de contrôle inaccessible, pas de SSH aux nœuds), il n'est pas exécutable tel quel — vérifié sur ce cluster ; la démarche ci-dessous reste valable pour un cluster kubeadm. Sur **k3s**, les composants du plan de contrôle ne sont pas des static pods mais des conteneurs gérés par k3s (config via `/etc/rancher/k3s/config.yaml` + `systemctl restart k3s`, root requis).

## Partie 1 — kube-scheduler en panne
Avec la commande renommée, le static pod ne démarre pas (crash loop), donc **aucun pod n'est jamais planifié** : `kubectl run nginx` crée l'objet dans l'API mais le pod reste `Pending` indéfiniment (aucune assignation de node).

Correction : restaurez `command: kube-scheduler` dans le manifest ; le kubelet redémarre le pod et les pods en attente sont immédiatement planifiés.

## Partie 2 — kube-controller-manager en panne
`kubectl scale deployment test --replicas=4` met à jour le spec, mais le **contrôleur ReplicaSet se trouve dans kube-controller-manager** ; avec le chemin `--kubeconfig` cassé, il ne peut pas s'authentifier auprès de l'API server et ne réconcilie jamais — aucun nouveau pod n'est créé, le deployment reste à 2/4.

Correction : restaurez le chemin `--kubeconfig` correct. Le controller manager redémarre, constate 2 pods en cours d'exécution contre 4 souhaités, et crée les pods manquants.

## Partie 3 — Certificat kube-apiserver en panne
`kubectl get pods` échoue avec :
```
The connection to the server ... was refused - did you specify the right host or port?
# ou : tls: failed to verify certificate: x509: certificate signed by unknown authority
```
Investigation :
```bash
sudo ctr -n k8s.io containers list | grep kube-apiserver
sudo crictl logs <apiserver-container-id>    # « failed to load certificate ... apiserver.crte »
sudo journalctl -u kubelet -f
sudo crictl ps | grep etcd                    # etcd continue de fonctionner
sudo cat /var/log/pods/kube-system_kube-apiserver*/kube-apiserver/*.log | tail -n 50
```
Correction : restaurez `--tls-cert-file=/etc/kubernetes/pki/apiserver.crt` ; le kubelet redémarre le static pod et l'accès à l'API revient.

## Partie 4 — Nodes workers

1. **Kubelet arrêté :** `kubectl get nodes` affiche `worker1` en `NotReady,SchedulingDisabled` après ~40 s (expiration du node lease). Les pods en cours d'exécution restent mais le node n'accepte rien. `service kubelet start` ramène le node en `Ready`.

2. **Mauvais CA du kubelet :** le kubelet ne peut pas valider les certificats clients de l'API server :
```
journalctl : « x509: certificate signed by unknown authority » / « failed to load kubelet config »
```
Correction : restaurez `clientCAFile: /etc/kubernetes/pki/ca.crt`.

3. **Mauvais endpoint de l'API server :** kubelet.conf pointe vers `https://10.0.101.139:6445` où rien n'écoute :
```
journalctl : « connection refused » lors du contact avec https://10.0.101.139:6445
```
Le node passe en `NotReady`. Correction : restaurez `server: https://10.0.101.139:6443`, redémarrez le kubelet.

## Méthode générale pour les problèmes du control plane
1. `kubectl get pods -n kube-system` — quel static pod n'est pas Running ?
2. `kubectl describe pod <component> -n kube-system` — événements et dernier état.
3. `crictl ps`/`crictl logs` sur le node — erreurs de démarrage du composant.
4. Les manifests des static pods se trouvent dans `/etc/kubernetes/manifests` — corrigez le YAML, le kubelet redémarre le composant automatiquement.
