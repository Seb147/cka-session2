# W07 : Namespaces — Solutions

## Tâche 1
```bash
kubectl create namespace dev-team
```

## Tâche 2
```bash
kubectl get namespaces      # ou : kubectl get ns
```
Par défaut, un cluster contient `default`, `kube-system`, `kube-public` et `kube-node-lease`.
## Tâche 3

```bash
kubectl config set-context --current --namespace=dev-team
```
> ⚠️ Cette commande modifie le kubeconfig de façon persistante ; si le fichier n'est pas inscriptible (ex. `/etc/rancher/k3s/k3s.yaml`), travaillez sur une copie (`cp` vers `/tmp` + `export KUBECONFIG=...`). Le namespace du contexte reste ensuite actif pour toutes les commandes sans `-n` (pensez à le réinitialiser en fin de TP).

## Tâche 4
```bash
kubectl run ns-test --image=nginx --restart=Never
kubectl get pods            # ns-test apparaît ; nous sommes dans dev-team
kubectl get pods -n default # vide
```
Le Pod a été créé dans `dev-team`, car le contexte est désormais limité à ce Namespace.

## Tâche 5
```bash
kubectl config set-context --current --namespace=default
kubectl delete namespace dev-team
```
La suppression d'un Namespace **supprime toutes les ressources qu'il contient**. Le Namespace passe à l'état `Terminating` pendant que son contenu est supprimé.
