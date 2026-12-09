# W99 : CKA Test — Exercices (Simulation d'examen)

## Conditions de l'examen

Vous avez **90 minutes** pour résoudre les **10 problèmes** ci-dessous (comme le vrai examen CKA : 2 heures, mais le but ici est de s'entraîner dans un format légèrement plus court). Un cluster Kubernetes est disponible (contexte `kubectl config use-context kubernetes-admin@kubernetes` par défaut, sauf indication contraire).

Règles :
- Travaillez exclusivement en ligne de commande (`kubectl`, `etcdctl`, `kubeadm`...), comme le jour de l'examen.
- La documentation officielle (https://kubernetes.io/docs/) est autorisée.
- Ne modifiez pas les objets autres que ceux demandés.
- Chaque problème est indépendant, sauf mention contraire. Si vous êtes bloqué, passez au suivant.
- Les problèmes **3 et 4** (etcd, upgrade kubeadm) requièrent un accès au control-plane : ils ne sont pas réalisables sur le cluster EKS de formation (nodes workers uniquement). Traitez-les comme des questions écrites : rédigez la séquence complète de commandes puis vérifiez-la dans `solutions.md`.

Barème indicatif : chaque problème vaut ~10 points, comme les poids des domaines de la certification CKA.

---

## Problème 1 — RBAC (Contrôle d'accès) - OK 10 pts

Contexte : vous travaillez sur le cluster **cluster1**.

1. Créez un namespace nommé `audit`.
2. Créez un rôle `pod-reader` dans le namespace `audit` autorisant uniquement les verbes `get`, `watch` et `list` sur les Pods.
3. Créez un RoleBinding nommé `pod-reader-binding` dans le namespace `audit` qui lie le rôle `pod-reader` à l'utilisateur `jane`.
4. Vérifiez, avec `kubectl auth`, que l'utilisateur `jane` peut lister les Pods dans `audit` mais **pas** créer de Pods dans ce namespace.

## Problème 2 — Maintenance de nœud - OK 8 pts

Contexte : sur le cluster **cluster1**, le nœud `node1` doit subir une maintenance.

1. Drainez le nœud `node1` en évacuant tous les Pods de manière sécurisée, **en ignorant** les DaemonSets.
2. Après la maintenance, réactivez la planification sur `node1`.
3. Vérifiez qu'aucun Pod d'application ne reste bloqué (si un Pod de votre déploiement de test n'est plus programmable, corrigez la cause).

-> Utiliser '--delete-emptydir-data' avec kubectl drain :
-> kubectl drain node1 --ignore-daemonsets --delete-emptydir-data
-> Sinon les pods utilisant un emptyDir ne seront pas évincés
-> 
->     --delete-emptydir-data=false:
->         Continue even if there are pods using emptyDir (local data that will be deleted when the node is drained).

## Problème 3 — Sauvegarde et restauration d'etcd - OK 5 pts

Contexte : sur le cluster **cluster1** (control-plane), les certificats et la config etcd se trouvent dans `/etc/kubernetes/pki/etcd/` et `/etc/kubernetes/manifests/etcd.yaml`.

1. Créez un snapshot etcd nommé `/var/backups/etcd-snapshot.db` (utilisez l'adresse etcd `https://127.0.0.1:2379`, `cacert`, `cert` et `key` appropriés).
2. Vérifiez que le fichier existe et sa taille.
3. Un désastre survient : le namespace `inventory` a été supprimé par erreur. Restaurez le cluster à partir de votre snapshot vers `/var/lib/etcd-restore` puis remettez etcd en service avec ces données restaurées.
4. Vérifiez que le namespace `inventory` est de retour (les Pods peuvent mettre quelques minutes à revenir).

> Un script `prepare-restore.sh` et un namespace de test sont fournis sur le nœud control-plane pour ce problème.

## Problème 4 — Upgrade de cluster - OK 10 pts

Contexte : le cluster **cluster1** tourne en version `1.30.x`. Vous devez le mettre à jour vers la **prochaine version mineure disponible** (uniquement sur le control-plane ; le worker n'a pas besoin d'être upgradé pour cet exercice).

1. Mettez à jour le control-plane avec `kubeadm` : upgrade kubeadm, puis le control-plane, puis les kubelets éventuels du nœud control-plane.
2. Vérifiez la version du cluster et l'état des nœuds.
3. Ne touchez pas à CNI ni aux addons.

## Problème 5 — Déploiement, limites et planification - OK 10 pts

Contexte : cluster **cluster1**, namespace `prod`.

1. Créez le namespace `prod`.
2. Créez un Deployment nommé `api` avec 3 réplicas, image `nginx:1.25`, dans `prod`.
3. Ajoutez à son conteneur des requêtes/limites de ressources : requests `cpu: 250m, memory: 256Mi`, limits `cpu: 500m, memory: 512Mi`.
4. Faites en sorte que le Deployment place ses Pods **uniquement** sur les nœuds portant le label `disk=ssd` (déploiement re-créé, pas de modification sur les nœuds).
5. Vérifiez le nombre de réplicas prêts. S'il y a moins de 3 Pods programmés, ajoutez le label `disk=ssd` sur un nœud approprié.

## Problème 6 — NetworkPolicy - OK 8 pts

Contexte : cluster **cluster1**, namespace `restricted`.

1. Créez le namespace `restricted` puis un Pod `secure-pod` (image `nginx`) et un Pod `external-pod` (image `nginx`) dans ce namespace.
2. Créez une NetworkPolicy nommée `deny-all` dans `restricted` qui bloque **tout** trafic entrant vers les Pods du namespace par défaut.
3. Créez une seconde NetworkPolicy nommée `allow-from-external` qui autorise le trafic entrant vers les Pods du namespace `restricted` uniquement depuis les Pods portant le label `app=external` **du même namespace**.
4. Vérifiez avec un `wget` depuis `external-pod` (auquel vous ajouterez le label `app=external`) que `secure-pod` est joignable, et qu'il ne l'est **pas** depuis un Pod sans ce label.

-> Question pas claire, mais voici les réponses attendues :
-> `deny-all.yaml` :
-> 
-> ```yaml
-> apiVersion: networking.k8s.io/v1
-> kind: NetworkPolicy
-> metadata:
->   name: deny-all
->   namespace: restricted
-> spec:
->   podSelector: {}          # tous les Pods du namespace
->   policyTypes:
->   - Ingress
->   ingress: []              # aucun flux entrant autorisé
-> ```
-> 
-> `allow-from-external.yaml` :
-> 
-> ```yaml
-> apiVersion: networking.k8s.io/v1
-> kind: NetworkPolicy
-> metadata:
->   name: allow-from-external
->   namespace: restricted
-> spec:
->   podSelector: {}
->   policyTypes:
->   - Ingress
->   ingress:
->   - from:
->     - podSelector:
->         matchLabels:
->           app: external
-> ```

## Problème 7 — Exposition d'une application (Service + Ingress) - OK 10 pts

Contexte : cluster **cluster1**, namespace `ing-internal`.

1. Créez le namespace `ing-internal` et un Deployment `hello` (2 réplicas, image `nginx`, port 80) dedans.
2. Exposez-le avec un Service de type ClusterIP nommé `hello-svc` sur le port 80.
3. Créez une ressource Ingress nommée `hello-ingress` qui route tout trafic dont le host est `hello.example.com` vers le Service `hello-svc` sur le port 80.
4. Vérifiez que l'Ingress a bien une adresse attribuée, puis testez la résolution (curl via l'IP de l'Ingress avec l'entête `Host: hello.example.com`).

## Problème 8 — Stockage (PV / PVC)

Contexte : cluster **cluster1**, namespace `data`.

1. Créez un PersistentVolume nommé `pv-log` de type `hostPath`, chemin `/data/log`, capacité `1Gi`, mode d'accès `ReadWriteOnce`.
2. Créez un PersistentVolumeClaim nommé `pvc-log` dans le namespace `data`, demandant `1Gi` et `ReadWriteOnce`, avec un `storageClassName` vide (`storageClassName: ""`) pour se lier à `pv-log`.
3. Créez un Pod `logger` (image `busybox`, commande `sh -c "while true; do date >> /logs/app.log; sleep 5; done"`) qui monte `pvc-log` sur `/logs`.
4. Vérifiez que le PVC est `Bound` et que le fichier `app.log` se remplit (via `kubectl exec`).

## Problème 9 — Dépannage d'application (Troubleshooting)

Contexte : cluster **cluster1**, namespace `broken`. Un développeur signale que son application ne démarre pas.

1. Diagnostiquez le Pod `web-app` du namespace `broken` : il est en `CrashLoopBackOff`. Identifiez la cause (commande invalide dans le manifest) et corrigez-la pour que le Pod tourne. Le conteneur doit exécuter `nginx -g 'daemon off;'`.
2. Diagnostiquez le Pod `api-app` du namespace `broken` : il est en `ImagePullBackOff`. Corrigez le nom de l'image (`nginxx:latest` → `nginx:latest`) sans supprimer le Pod manuellement.
3. Le Deployment `svc-app` du même namespace tourne mais son Service `svc-svc` ne renvoie aucune réponse. Diagnostiquez (labels / selector) et corrigez le Service pour qu'il cible les Pods de `svc-app`.

## Problème 10 — Secrets, ConfigMaps et jsonpath

Contexte : cluster **cluster1**, namespace `cfg`.

1. Créez un Secret nommé `db-secret` de type `Opaque` avec les clés `DB_USER=admin` et `DB_PASS=s3cr3t`.
2. Créez un ConfigMap nommé `app-config` avec la clé `APP_MODE=production`.
3. Créez un Pod `conf-pod` (image `busybox`, commande `sleep 3600`) qui :
   - expose `DB_USER` et `DB_PASS` comme variables d'environnement issues du Secret,
   - expose `APP_MODE` comme variable d'environnement issue du ConfigMap,
   - monte le ConfigMap en volume sur `/etc/app` (fichier `APP_MODE` présent sur disque).
4. Vérifiez les variables d'environnement et le fichier dans le Pod.
5. Produisez, via `kubectl` et jsonpath uniquement, la liste triée des noms de tous les Pods de tous les namespaces, au format `pod1,pod2,pod3...` (une seule commande, sortie une seule ligne).

---

## Fin de l'épreuve

Comparez vos réponses avec `solutions.md`. Objectif de réussite : **au moins 7/10** avant de tenter la certification.
