# W17 : Static Pods — Solutions

> **Environnement** : cluster **k3s** sur 3 VMs — `k3s-cp` (control plane, service `k3s`), `k3s-w1` / `k3s-w2` (workers, service `k3s-agent`). Le kubelet est embarqué dans le binaire k3s ; son `--pod-manifest-path` par défaut est `/var/lib/rancher/k3s/agent/pod-manifests`, réservé à **root** (d'où le `sudo`). Ce répertoire est surveillé par le kubelet et accepte les manifests utilisateur, qui y persistent.

## Tâche 1 — Retrouver le répertoire des static pods
Sur `k3s-w2` :

```bash
ssh k3s-w2
sudo ls -la /var/lib/rancher/k3s/agent/pod-manifests/
# total 8 / drwxr-xr-x 2 root root 4096 ... .  (vide)
```

⚠️ Ne cherchez pas le flag dans `ps aux | grep k3s` : le kubelet est un composant **embarqué** dans le binaire k3s, et `--pod-manifest-path` est fixé en interne (non visible dans la ligne de commande du process, qui ne montre que les flags CLI de `k3s agent`). Le chemin par défaut documenté de k3s est `/var/lib/rancher/k3s/agent/pod-manifests`.

Le répertoire est **vide par défaut** sur un worker : contrairement à kubeadm, k3s ne lance **aucun composant en static pod** — CoreDNS, Traefik, metrics-server, local-path-provisioner sont des Deployments/DaemonSets ordinaires, déployés via le répertoire d'« Auto-Deploying manifests » du serveur (`/var/lib/rancher/k3s/server/manifests`, cf. Tâche 5). La preuve que `agent/pod-manifests` est bien le chemin surveillé vient de la Tâche 2 : on y dépose un manifest et le Pod apparaît sans kubectl.

## Tâche 2 — Créer un static pod
Sur `k3s-w2` (en root) :

```bash
sudo tee /var/lib/rancher/k3s/agent/pod-manifests/static-web.yaml <<'EOF'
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

Le kubelet surveille le répertoire (période de ~20 s par défaut) et démarre le Pod en quelques secondes — sans intervention de kubectl. Si rien n'apparaît : vérifiez l'extension `.yaml` et la syntaxe, puis `sudo systemctl restart k3s-agent`. Attention à ne pas confondre avec `/var/lib/rancher/k3s/server/manifests` (control plane) : ce dernier est appliqué via l'API (Auto-Deploying manifests, façon `kubectl apply`), il ne produit **pas** de static pods.

## Tâche 3 — Vérifier
Sur `k3s-cp` :

```bash
kubectl get pods
# static-web-nginx-k3s-w2   1/1     Running   ...
kubectl get pods -o wide   # NODE = k3s-w2
```

Le suffixe `-k3s-w2` est le hostname de la VM : c'est le **pod miroir** en lecture seule que le kubelet a créé côté API server. (Si le fichier portait un nom différent, attendez ~20 s ou redémarrez le service : `sudo systemctl restart k3s-agent`.)

Sur `k3s-w2`, vérification au niveau runtime :

```bash
sudo crictl --runtime-endpoint unix:///run/k3s/containerd/containerd.sock ps | grep static-web
# ou plus court : sudo k3s crictl ps (k3s embarque crictl et préconfigure le socket)
```

## Tâche 4 — Comportement
- `kubectl delete pod static-web-nginx-k3s-w2` : le Pod est supprimé puis **recrée immédiatement** par le kubelet, car le manifeste existe toujours dans le répertoire surveillé. C'est la preuve que la source de vérité est le fichier local, pas l'API server.
- `sudo rm /var/lib/rancher/k3s/agent/pod-manifests/static-web.yaml` : le kubelet **termine le Pod** (et son conteneur disparaît de `crictl ps`), et le pod miroir disparaît de `kubectl get pods`.

## Tâche 5 — Questions
- Les static pods sont gérés **directement par le kubelet**, pas par le kube-scheduler (aucune décision d'ordonnancement : le Pod tourne forcément sur le nœud qui porte le fichier) et pas par le contrôleur d'API server. Ils ignorent les taints (utile : le nœud control plane k3s est tainted `node-role.kubernetes.io/control-plane:NoSchedule`, mais ses static pods y tournent quand même).
- Non : ils ne peuvent pas être gérés par des Deployments/ReplicaSets ou tout autre contrôleur ; la seule source de vérité est le fichier de manifeste sur le nœud. L'API server n'expose qu'une copie en lecture seule, suffixée du nom du nœud.
- **k3s** : `/var/lib/rancher/k3s/agent/pod-manifests` (sur chaque nœud) est lu par le kubelet → **static pods** ; `/var/lib/rancher/k3s/server/manifests` (control plane uniquement) est lu par le serveur k3s qui **applique les manifests via l'API** (comme `kubectl apply`, avec les contrôleurs normaux) → pas des static pods.

## Bonus — Chemin « examen » (`/etc/kubernetes/manifests`)
Sur `k3s-w2`, en root :

```bash
sudo mkdir -p /etc/rancher/k3s /etc/kubernetes/manifests
sudo tee /etc/rancher/k3s/config.yaml <<'EOF'
kubelet-arg:
  - "pod-manifest-path=/etc/kubernetes/manifests"
EOF
sudo systemctl restart k3s-agent
```

Puis déposez `static-web.yaml` dans `/etc/kubernetes/manifests` (cf. Tâche 2) et vérifiez `kubectl get pods` (suffixe `-k3s-w2`). Pour annuler : supprimez `config.yaml` (ou l'entrée `kubelet-arg`) et redémarrez `k3s-agent`. À l'examen CKA (cluster kubeadm), ce chemin `/etc/kubernetes/manifests` est celui du `--pod-manifest-path` par défaut du kubelet — mais la mécanique est identique.
