# HowTo — Installer un cluster k3s sur vos 3 VMs

Chaque participant dispose de 3 VMs Ubuntu (1 control-plane + 2 workers) préparées
pour héberger son propre cluster Kubernetes. Ce guide installe un cluster **k3s**
léger et complet (Traefik, ServiceLB, local-path provisionner et metrics-server
embarqués), parfait pour réaliser les TPs de `formation/tp`.

> Pour vous connecter aux VMs, suivez d'abord `HowToConnect.md` (accès par l'IDE,
> alias SSH `<participant>-cp`, `<participant>-worker-1`, `<participant>-worker-2`).

## 0. Prérequis

- VMs accessibles en SSH depuis l'IDE (alias `<participant>-cp` etc.).
- Une seule fois par VM : les services kubeadm installés automatiquement à la
  création des VMs (kubelet, containerd) entrent en conflit avec k3s
  (port 10250) — désactivez-les :

```bash
sudo systemctl disable --now kubelet containerd
```

## 1. Installer le serveur k3s (control-plane)

Connectez-vous au control-plane (`ssh <participant>-cp`) puis :

```bash
# IP privée de la VM (pour que les nœuds se joignent via le VPC)
PRIVATE_IP=$(hostname -I | awk '{print $1}')

curl -sfL https://get.k3s.io | sudo sh -s - server \
  --node-ip=$PRIVATE_IP \
  --write-kubeconfig-mode 644
```

L'installation prend ~1 minute. Configurez ensuite `kubectl` (le binaire
`kubectl` de k3s lit automatiquement `/etc/rancher/k3s/k3s.yaml`, mais on copie
aussi le kubeconfig pour `~/.kube/config`) :

```bash
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $USER:$USER ~/.kube/config

# Complétion kubectl (optionnel)
echo "source <(kubectl completion bash)" >> ~/.bashrc
echo "alias k=kubectl" >> ~/.bashrc
source ~/.bashrc
```

Récupérez le token de join (il servira pour les workers) :

```bash
sudo cat /var/lib/rancher/k3s/server/node-token
```

## 2. Joindre les 2 workers

Sur chaque worker (`ssh <participant>-worker-1` puis `ssh <participant>-worker-2`),
après avoir désactivé kubelet/containerd (étape 0) :

```bash
PRIVATE_IP=$(hostname -I | awk '{print $1}')

curl -sfL https://get.k3s.io | \
  K3S_URL=https://<IP-PRIVÉE-DU-CONTROL-PLANE>:6443 \
  K3S_TOKEN=<TOKEN-RÉCUPÉRÉ-À-L'ÉTAPE-1> \
  sh -s - agent --node-ip=$PRIVATE_IP
```

> L'IP privée du control-plane est visible avec `hostname -I` sur
> `<participant>-cp`, ou dans `~/.ssh/config` de l'IDE (`HostName` de
> `<participant>-cp`).

## 3. Tests de validation

Depuis le control-plane (`ssh <participant>-cp`) :

### T1 — Les 3 nœuds sont Ready

```bash
kubectl get nodes -o wide
# Attendu : 3 nodes, STATUS = Ready (1 server + 2 agents)
```

### T2 — Un pod se déploie et répond

```bash
kubectl create deployment howto-test --image=nginx:1.27-alpine
kubectl rollout status deployment/howto-test
kubectl get pods -o wide
```

### T3 — Service LoadBalancer : klipper-lb publie le port sur les nœuds

```bash
kubectl expose deployment howto-test --name howto-test-lb \
  --port 8080 --target-port 80 --type LoadBalancer

kubectl get svc howto-test-lb
# EXTERNAL-IP passe de <pending> à l'IP du nœud (klipper-lb)

curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8080/
# Attendu : 200
```

### T4 — Ingress via Traefik (port 80 des nœuds)

```bash
kubectl create ingress howto-test \
  --rule="test.local/*=howto-test:80" --class=traefik

curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: test.local' http://localhost:80/
# Attendu : 200
```

### T5 — Accès depuis Internet (routage par la workstation)

Le nginx de la workstation route `http://<participant>.<training-dns>.formations.neosoft-training.fr`
vers le port 80 de vos 3 nœuds. Depuis l'IDE (ou n'importe quel navigateur) :

```bash
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: test.local' \
  http://<participant>.kubernetes-cka.formations.neosoft-training.fr/
# Attendu : 200 (502 tant que Traefik/ingress n'est pas prêt)
```

### T6 — Nettoyage des ressources de test

```bash
kubectl delete ingress/howto-test service/howto-test-lb deployment/howto-test
```

## 4. Ce que k3s fournit pour les TPs

| Composant | Détail |
|---|---|
| CNI (flannel + kube-router) | Network Policies supportées (TP W22/W27) |
| Traefik + ServiceLB | Ingress (W26) et Gateway API possibles (W44) |
| local-path-provisioner | StorageClass `local-path` (W29/W30/W31) |
| metrics-server | `kubectl top` (W11/W42) |

Les VMs ont déjà : swap désactivé, modules noyau `overlay`/`br_netfilter` et
sysctls configurés, `curl` disponible.

## 5. Réinstaller / désinstaller

```bash
# Sur un worker :  sudo /usr/local/bin/k3s-agent-uninstall.sh
# Sur le serveur : sudo /usr/local/bin/k3s-uninstall.sh
```

Puis rejouez les étapes 1 et 2. Pour repartir de zéro avec kubeadm à la place,
les binaires kubeadm/kubelet/kubectl sont pré-installés (réactivez
`sudo systemctl enable --now containerd kubelet`).
