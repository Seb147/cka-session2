# W28bis: Admission Controllers — Exercices

Fichiers concernés :
- `/etc/kubernetes/manifests/kube-apiserver.yaml` (kubeadm)
- `/var/snap/microk8s/current/args/kube-apiserver` (MicroK8s)

Vérifiez le serveur d'API en cours d'exécution : `ps aux | grep kube-apiserver`

## Étape 1 — Activer le contrôleur d'admission NamespaceLifecycle
Ouvrez le fichier de configuration du serveur d'API et ajoutez le drapeau suivant :

```
--enable-admission-plugins=NamespaceLifecycle
```

Redémarrez MicroK8s pour appliquer les changements :

```bash
microk8s stop && microk8s start
```
(ou redémarrez le Pod kubelet/etcd dans un cluster kubeadm)

## Étape 2 — Tester le contrôleur d'admission NamespaceLifecycle
Créez un nouveau namespace :

```bash
kubectl create namespace test-namespace
```

Essayez de créer une ressource dans ce namespace **pendant qu'il est en cours de suppression** :

```bash
kubectl delete namespace test-namespace --now
kubectl run nginx --image=nginx -n test-namespace
```

Observez l'erreur indiquant que vous ne pouvez pas créer de ressources dans un namespace en cours de terminaison.

## Étape 3 — Désactiver le contrôleur d'admission
Retirez la ligne précédemment ajoutée du fichier de configuration du serveur d'API, puis redémarrez à nouveau MicroK8s.

## Étape 4 — Refaire le test
Répétez l'étape 2 sans le contrôleur d'admission NamespaceLifecycle et observez les différences.

## Conclusion
Avec le contrôleur activé, la création de ressources dans un namespace **en cours de terminaison** est rejetée. Sans lui, la création est autorisée même si le namespace est en train d'être démantelé.
