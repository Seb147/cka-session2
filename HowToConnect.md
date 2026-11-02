# HowToConnect — Accéder aux VMs Kubernetes de votre environnement

Chaque participant dispose de **3 VMs Ubuntu** (dans le VPC AWS de la formation) sur
lesquelles il déploie son **propre cluster Kubernetes kubeadm**, en plus du cluster
EKS partagé de démonstration.

## 1. Vos 3 VMs

| Alias SSH | Rôle | Instance |
|---|---|---|
| `<participant>-cp` | Control-plane (kubeadm init, ingress) | `t3.large` |
| `<participant>-worker-1` | Worker | `t3.large` |
| `<participant>-worker-2` | Worker | `t3.large` |

- `<participant>` est votre identifiant au format *slug* : nom en minuscules, espaces
  et caractères spéciaux remplacés par des tirets. Exemple : `Marie Dupont` →
  `marie-dupont`.
- Les VMs ont **containerd, kubeadm, kubelet et kubectl déjà installés** (swap
  désactivé, modules noyau et sysctls configurés). Tout est prêt pour `kubeadm init`.
- Les VMs sont **arrêtées automatiquement** en dehors des horaires de formation
  (démarrage/arrêt planifiés, par défaut 8h–20h Europe/Paris) — les données sont
  conservées sur le disque.

## 2. Se connecter (méthode recommandée : l'IDE)

1. Ouvrez l'IDE : `https://<training-dns>.formations.neosoft-training.fr/ide`
   (mot de passe fourni par le formateur, aussi envoyé par e-mail au déploiement).
2. Ouvrez un terminal dans l'IDE (`` Ctrl+` ``) — vous êtes dans l'environnement de
   formation qui a déjà accès aux VMs.
3. Connectez-vous à vos VMs avec les alias SSH pré-configurés :

```bash
ssh marie-dupont-cp        # control-plane
ssh marie-dupont-worker-1  # worker 1
ssh marie-dupont-worker-2  # worker 2
```

Pas de mot de passe ni d'IP à retenir : la clé privée de la formation et la
configuration SSH (fichier `~/.ssh/config` dans l'IDE) sont déployées
automatiquement par le playbook.

> 💡 Les adresses IP privées réelles figurent dans `~/.ssh/config` de l'IDE, ou
> dans `generated/terraform.yml` (clé `participant_clusters`) côté formateur.

## 3. Se connecter depuis votre poste (avancé)

Les VMs ne sont **pas exposées directement sur Internet** (security group restreint
à la workstation). Depuis votre poste, il faut passer par la workstation en
jump-host, avec la clé privée de la formation fournie par le formateur :

```bash
ssh -J ubuntu@<training-dns>.formations.neosoft-training.fr ubuntu@<ip-privée-vm>
```

## 4. Déployer votre cluster kubeadm

Sur le control-plane (`ssh <participant>-cp`) :

```bash
sudo kubeadm init --pod-network-cidr=10.244.0.0/16
mkdir -p $HOME/.kube && sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config && sudo chown $(id -u):$(id -g) $HOME/.kube/config
kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml
```

Sur chacun des deux workers, exécutez la commande `kubeadm join ...` affichée à la
fin du `kubeadm init` (récupérable ensuite avec
`kubeadm token create --print-join-command` sur le control-plane).

Vérification :

```bash
kubectl get nodes   # 3 nœuds Ready
```

## 5. Ingress — rendre vos services accessibles depuis Internet

La workstation route le trafic HTTP vers le **NodePort 80** de votre cluster.
Enregistrez un Ingress controller publié en NodePort 80/443, par exemple :

```bash
helm repo add traefik https://traefik.github.io/charts
helm install traefik traefik/traefik \
  --namespace traefik --create-namespace \
  --set service.type=NodePort \
  --set 'ports.web.nodePort=80' \
  --set 'ports.websecure.nodePort=443'
```

Vos Ingress sont alors accessibles publiquement sur :

```
http://<participant>.<training-dns>.formations.neosoft-training.fr
```

(exemple : `http://marie-dupont.kubernetes-cka.formations.neosoft-training.fr` —
enregistrement DNS créé automatiquement par Terraform, routé par le Nginx de la
workstation vers vos 3 nœuds).

> Les autres NodePorts (graphana, prometheus, ...) peuvent être exposés via le
> mécanisme de routage par ports de la workstation (variables
> `participant_published_service_templates` / `participant_hosts`).

## 6. Cluster EKS partagé

Le cluster EKS de démonstration reste accessible depuis l'IDE : `kubectl` est déjà
configuré (`kubectl config get-contexts` pour le voir). Vos TPs se font sur **votre
propre cluster** (contexte créé après le `kubeadm init`), sauf indication contraire
du formateur.

## 7. En cas de problème

- `ssh: connect to host ...` → vérifiez l'heure : les VMs sont arrêtées la nuit et
  redémarrent à l'heure de début de la formation.
- `Permission denied (publickey)` → la clé est dans `~/.ssh/id_rsa` de l'IDE ;
  vérifiez avec `ls -l ~/.ssh/`.
- Une VM ne répond plus → demandez au formateur (redémarrage possible via AWS/SSM).
