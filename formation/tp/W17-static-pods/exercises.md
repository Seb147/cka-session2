# W17 : Static Pods — Exercices

> **Environnement** : cluster **k3s** sur 3 VMs — `k3s-cp` (control plane, service `k3s`), `k3s-w1` et `k3s-w2` (workers, service `k3s-agent`). Le nom du nœud correspond au hostname de la VM.
>
> Sur k3s, le kubelet est **embarqué** dans le binaire k3s et son répertoire de manifestes statiques est `/var/lib/rancher/k3s/agent/pod-manifests` (réservé à **root**). Ce répertoire existe sur **tous** les nœuds : le control plane k3s exécute aussi un agent.

## Tâche 1 — Retrouver le répertoire des static pods
Connectez-vous à `k3s-w2` (SSH).

⚠️ Sur k3s, le kubelet est **embarqué** dans le binaire k3s : son flag `--pod-manifest-path` n'apparaît **pas** dans `ps aux` (seuls les flags CLI passés à `k3s agent`/`k3s server` sont visibles). C'est k3s qui le fixe en interne à `/var/lib/rancher/k3s/agent/pod-manifests` (réservé à **root**).

Vérifiez que le répertoire existe sur le nœud :

```bash
sudo ls -la /var/lib/rancher/k3s/agent/pod-manifests/
```

Il est **vide par défaut** sur un worker : k3s n'y place rien sauf configuration spéciale. Le seul moyen de prouver que c'est bien le bon chemin est la Tâche 2 (déposer un manifest et voir le Pod apparaître).

## Tâche 2 — Créer un static pod
Toujours sur `k3s-w2`, en root, créez un manifeste `static-web.yaml` dans le répertoire trouvé en Tâche 1, décrivant un Pod nommé `static-web-nginx` avec l'image `nginx`.

Rappel : les static pods sont définis par des fichiers placés dans le répertoire de manifestes du kubelet **sur le nœud lui-même** — pas de `kubectl apply` ici.

## Tâche 3 — Vérifier
De retour sur `k3s-cp`, vérifiez que le Pod existe :

```bash
kubectl get pods     # le nom est suffixé par le hostname du nœud, ex. static-web-nginx-k3s-w2
kubectl get pods -o wide
```

Sur `k3s-w2`, vérifiez le conteneur avec crictl (socket containerd de k3s) :

```bash
sudo crictl --runtime-endpoint unix:///run/k3s/containerd/containerd.sock ps | grep static-web
# ou plus court : sudo k3s crictl ps (k3s embarque crictl et préconfigure le socket)
```

## Tâche 4 — Comportement
- Essayez de supprimer le static pod avec `kubectl delete pod static-web-nginx-k3s-w2`. Que se passe-t-il ?
- Supprimez le fichier de manifeste sur `k3s-w2`. Que se passe-t-il ? (Vérifiez aussi côté conteneur avec `crictl ps`.)

## Tâche 5 — Questions
- Qui gère les static pods ? Sont-ils ordonnancés par kube-scheduler ?
- Les static pods peuvent-ils être gérés par des Deployments/ReplicaSets ?
- **Question k3s** : quelle est la différence entre `/var/lib/rancher/k3s/agent/pod-manifests` (nœuds) et `/var/lib/rancher/k3s/server/manifests` (control plane) ? Lesquels produisent des static pods ?

## Bonus (facultatif) — Chemin « examen »
Configurez k3s pour que le kubelet utilise `/etc/kubernetes/manifests` (chemin habituel des clusters kubeadm, utilisé à l'examen CKA), sur `k3s-w2` uniquement, via `/etc/rancher/k3s/config.yaml` + `kubelet-arg`, puis redémarrez `k3s-agent` et refaites la Tâche 2.
