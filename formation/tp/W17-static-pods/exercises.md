# W17 : Static Pods — Exercices

## Tâche 1 — Créer un static pod
Créez un **static pod** exécutant `nginx` sur le nœud `Worker2`.

Rappel : les static pods sont définis par des manifestes placés dans le répertoire de manifestes du kubelet (`--pod-manifest-path`, généralement `/etc/kubernetes/manifests`) **sur le nœud lui-même**.

- Connectez-vous à `Worker2` (SSH).
- Créez un fichier `/etc/kubernetes/manifests/static-web.yaml` décrivant un Pod nommé `static-web-nginx` avec l'image `nginx`.

## Tâche 2 — Vérifier
De retour sur le control plane, vérifiez que le Pod existe :

```bash
kubectl get pods     # le nom est suffixé par le nom du nœud, ex. static-web-nginx-worker2
kubectl get pods -o wide
```

Sur le nœud, vous pouvez aussi vérifier avec :
```bash
crictl ps
```

## Tâche 3 — Comportement
- Essayez de supprimer le static pod avec `kubectl delete pod static-web-nginx-worker2`. Que se passe-t-il ?
- Supprimez le fichier de manifeste sur le nœud. Que se passe-t-il ?

## Tâche 4 — Questions
- Qui gère les static pods ? Sont-ils ordonnancés par kube-scheduler ?
- Les static pods peuvent-ils être gérés par des Deployments/ReplicaSets ?
