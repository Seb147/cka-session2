# W28bis: Admission Controllers — Solutions

> ⚠️ **Environnement** : les Étapes 1, 3 et 4 (modification des flags du kube-apiserver) supposent un plan de contrôle auto-géré (kubeadm/MicroK8s/k3s) — impossible sur un cluster **EKS géré**. L'Étape 2 (comportement de `NamespaceLifecycle`, activé par défaut) est en revanche vérifiable sur n'importe quel cluster, y compris EKS : `kubectl delete namespace test-namespace --now` suivi de `kubectl run nginx --image=nginx -n test-namespace` renvoie bien `Error from server (Forbidden): pods "nginx" is forbidden: unable to create new content in namespace test-namespace because it is being terminated` (vérifié).

## Étape 1
Éditez `/var/snap/microk8s/current/args/kube-apiserver` (MicroK8s) ou ajoutez au `command`/`args` de `/etc/kubernetes/manifests/kube-apiserver.yaml` (kubeadm) :

```
--enable-admission-plugins=NamespaceLifecycle
```

```bash
microk8s stop && microk8s start
# kubeadm : le kubelet redémarre automatiquement le static pod ; vérifiez avec
ps aux | grep kube-apiserver | grep admission-plugins
```
> k3s : pas de static pod kube-apiserver — configurez via `/etc/rancher/k3s/config.yaml` (root) :
> ```yaml
> kube-apiserver-arg:
> - enable-admission-plugins=NamespaceLifecycle
> ```
> puis `systemctl restart k3s`.

## Étape 2
```bash
kubectl create namespace test-namespace
kubectl delete namespace test-namespace --now
kubectl run nginx --image=nginx -n test-namespace
# Error from server (Forbidden): pods "nginx" is forbidden:
# unable to create new content in namespace test-namespace
# because it is being terminated
```
(Le rejet provient du plugin d'admission `NamespaceLifecycle` lui-même — pas d'un webhook nommé `namespace.lifecycle.kubernetes.io`.)

## Étape 3
Retirez la ligne `--enable-admission-plugins=NamespaceLifecycle` et redémarrez :

```bash
microk8s stop && microk8s start
```
(Remarque : dans les versions récentes de Kubernetes, NamespaceLifecycle est toujours activé par défaut ; l'exercice ne fait que démontrer le mécanisme.)

## Étape 4
```bash
kubectl run nginx --image=nginx -n test-namespace
# Le Pod est accepté (la création réussit) alors même que le namespace est Terminating.
```
L'objet est créé mais sera supprimé peu après, avec le contenu du namespace.

## Conclusion
Le plugin d'admission `NamespaceLifecycle` rejette les requêtes de création/mise à jour sur les namespaces à l'état `Terminating`, garantissant la cohérence pendant la suppression d'un namespace.
