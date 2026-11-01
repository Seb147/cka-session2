# W21 : KubeConfig — Solutions

## Tâche 1
```bash
kubectl config set-cluster devops-cluster --server=https://10.0.101.139:6443 --insecure-skip-tls-verify=true
```

## Tâche 2
```bash
kubectl config set-credentials devops --client-key=devops.key --client-certificate=devops.crt
```

## Tâche 3
```bash
kubectl config set-context devops-ctx --cluster=devops-cluster --user=devops --namespace=default
kubectl config use-context devops-ctx
```

## Tâche 4
```bash
kubectl config current-context   # devops-ctx
kubectl get nodes                # sur un cluster kubeadm : Error from server (Forbidden)
```
Le certificat authentifie l'utilisateur (`CN=devops`), mais l'authentification n'est pas l'autorisation : sans Role/ClusterRoleBinding, l'API server répond `403 Forbidden`.
> Sur un cluster **EKS** (vérifié sur ce cluster) : l'authentification par certificat client n'est pas acceptée (EKS utilise IAM/aws-iam-authenticator et OIDC), la requête échoue donc avant l'autorisation avec `error: You must be logged in to the server (Unauthorized)` (401). Le certificat du W20 n'y est d'ailleurs jamais émis : la CSR est approuvée mais jamais signée, le plan de contrôle géré n'exécutant pas le contrôleur de signature.

## Tâche 5
- Par défaut dans `$HOME/.kube/config` (ou via la variable d'environnement `KUBECONFIG` / l'option `--kubeconfig`).
- Trois sections principales : **clusters** (endpoints des API servers), **users** (identifiants), **contexts** (une combinaison cluster + utilisateur + namespace que `kubectl` utilise).
