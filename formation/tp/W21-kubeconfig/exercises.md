# W21 : KubeConfig — Exercices

> S'appuie sur le certificat utilisateur `devops` créé dans W20.

## Tâche 1 — Ajouter un cluster
Ajoutez un nouveau cluster nommé `devops-cluster` à votre kubeconfig (utilisez un endpoint arbitraire, par ex. `https://10.0.101.139:6443`) :

```bash
kubectl config set-cluster devops-cluster --server=https://10.0.101.139:6443 --insecure-skip-tls-verify=true
```

## Tâche 2 — Ajouter les identifiants de l'utilisateur
Ajoutez l'utilisateur `devops` avec sa clé et son certificat client :

```bash
kubectl config set-credentials devops --client-key=devops.key --client-certificate=devops.crt
```

## Tâche 3 — Créer un contexte
Créez un contexte nommé `devops-ctx` associant l'utilisateur `devops` au cluster `devops-cluster`, puis basculez dessus.

## Tâche 4 — Tester
```bash
kubectl config current-context
kubectl get nodes
kubectl get pods
```
- Quelle erreur obtenez-vous si l'utilisateur n'a pas de permissions RBAC ?

## Tâche 5 — Questions
- Où `kubectl` stocke-t-il sa configuration par défaut ?
- Quelles sont les trois sections principales d'un fichier kubeconfig ?
