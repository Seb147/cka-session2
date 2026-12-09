# W99 : CKA Test — Solutions et explications

> Chaque solution rappelle la commande attendue puis explique le pourquoi, comme le corrigerait un examinateur. Les noms de contextes/chemins sont ceux utilisés dans les énoncés ; adaptez-les à votre environnement.
>
> **Testé sur le cluster EKS de formation (k8s 1.37)** : les problèmes 1, 2, 5 à 10 ont été validés en pratique. Les problèmes 3 et 4 requièrent un control-plane kubeadm (comme le jour de l'examen) et ne sont pas exécutables sur l'EKS partagé : ce sont des questions écrites.

---

## Problème 1 — RBAC

```bash
kubectl create namespace audit

kubectl create role pod-reader \
  --namespace=audit \
  --verb=get,watch,list \
  --resource=pods

kubectl create rolebinding pod-reader-binding \
  --namespace=audit \
  --role=pod-reader \
  --user=jane
```

Vérification :

```bash
kubectl auth can-i list pods --namespace=audit --as=jane      # yes
kubectl auth can-i get pods --namespace=audit --as=jane       # yes
kubectl auth can-i create pods --namespace=audit --as=jane    # no
```
kubectl config set-context --current --namespace=
**Explications :**
- Un `Role` est limité à un namespace (un `ClusterRole` s'appliquerait à tout le cluster). On limite ici les verbes à `get`, `watch`, `list` — `create` est volontairement absent, d'où le `no` au dernier test.
- Le `RoleBinding` fait le lien entre le rôle et le sujet (utilisateur, groupe ou ServiceAccount). `--as=jane` permet d'imiter l'utilisateur via l'impersonation, l'outil standard pour vérifier des droits RBAC.
- Équivalent YAML de la vérification : `kubectl auth can-i --list --as=jane -n audit` montre les droits effectifs.

---

## Problème 2 — Maintenance de nœud

```bash
kubectl drain node1 --ignore-daemonsets --delete-emptydir-data

# ... maintenance ...

kubectl uncordon node1

kubectl get nodes
kubectl get pods -A -o wide | grep node1
```

**Explications :**
- `drain` marque le nœud `NoSchedule` puis évince les Pods. `--ignore-daemonsets` est indispensable : les Pods de DaemonSets appartiennent au nœud et ne peuvent pas être déplacés ; sans cette option la commande refuse de s'exécuter.
- Si des **Pods nus** (non créés par un contrôleur) tournent sur le nœud, drain échoue aussi : ajoutez `--force` (testé sur le cluster de formation). Ils seront évacués sans être recréés.
- `--delete-emptydir-data` est nécessaire si des Pods utilisent des volumes `emptyDir` (leur donnée étant jetable, l'éviction les supprimerait sinon).
- `uncordon` remet le nœud en `Ready, schedulable`. Les Pods évacués ne reviennent pas automatiquement sur le nœud : c'est normal, les nouveaux Pod seront planifiés dessus au besoin.
- Si un Pod reste en `Pending` après uncordon, vérifiez qu'aucun taint résiduel n'est présent (`kubectl describe node node1 | grep -i taint`) et que les PodDeployments n'exigent pas d'affinité incompatible.

---

## Problème 3 — Sauvegarde et restauration d'etcd

> ⚠️ Non exécutable sur le cluster EKS de formation (etcd est managé par AWS, aucun accès control-plane). À traiter comme une question écrite ; c'est la séquence exacte attendue à l'examen.

```bash
export ETCDCTL_API=3

ETCDCTL_API=3 etcdctl snapshot save /var/backups/etcd-snapshot.db \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key

ETCDCTL_API=3 etcdctl snapshot status /var/backups/etcd-snapshot.db -w table
ls -lh /var/backups/etcd-snapshot.db
```

Restauration :

```bash
ETCDCTL_API=3 etcdctl snapshot restore /var/backups/etcd-snapshot.db \
  --data-dir=/var/lib/etcd-restore
```

Puis bascule etcd sur les données restaurées (éditer le manifest statique) :

```bash
vi /etc/kubernetes/manifests/etcd.yaml
```

Modifiez (ou ajoutez) dans `spec.containers.command` :

```yaml
- --data-dir=/var/lib/etcd-restore
```

Attendez ~1 minute (le kubelet recrée le Pod statique d'etcd automatiquement), puis :

```bash
kubectl get ns inventory
kubectl get pods -n inventory
```

**Explications :**
- `etcdctl` exige `ETCDCTL_API=3` (l'API v2, obsolète, ne connaît pas `snapshot`). Les trois flags `--cacert/--cert/--key` pointent vers les certificats du PKI etcd ; sans eux, la connexion TLS est refusée. Les chemins exacts sont dans `spec.containers.command` du manifest etcd (`/etc/kubernetes/manifests/etcd.yaml`), c'est le réflexe à avoir le jour J.
- `snapshot restore` crée un **nouveau répertoire de données** à partir du snapshot ; on n'écrase jamais `/var/lib/etcd` directement pour pouvoir revenir en arrière.
- Sur le control-plane, etcd est un Pod statique : modifier son manifest fait redémarrer le Pod par le kubelet, ce qui recharge les données depuis le `--data-dir` restauré. Tous les objets présents dans le snapshot reviennent (le namespace `inventory` inclus) ; les Pods sont recréés par leurs contrôleurs, ce qui prend quelques minutes.
- Le jour de l'examen, seul `snapshot save` et `restore` sont souvent demandés ; connaître le chemin des certificats fait gagner un temps précieux.

---

## Problème 4 — Upgrade de cluster

> ⚠️ Non exécutable sur le cluster EKS de formation (les upgrades sont managés par AWS, pas de kubeadm). À traiter comme une question écrite ; séquence ci-dessous à connaître par cœur.

```bash
# 1. Identifier la prochaine version (pas de saut de mineure !)
kubectl get nodes
apt update
apt-cache madison kubeadm     # ou kubeadm upgrade plan

# 2. Upgrader kubeadm sur le control-plane (ex. passage 1.30 -> 1.31)
apt-get install -y kubeadm=1.31.*     # adapter selon l'OS

# 3. Planifier puis appliquer
kubeadm upgrade plan
kubeadm upgrade apply v1.31.1         # version mineure exacte vue dans le plan

# 4. Upgrader kubelet et kubectl sur le control-plane
apt-get install -y kubelet=1.31.1-* kubectl=1.31.1-*
sudo systemctl daemon-reload
sudo systemctl restart kubelet

# 5. Vérifier
kubectl get nodes
```

**Explications :**
- kubeadm n'autorise qu'**une seule version mineure à la fois** : passer de 1.30 à 1.32 directement échoue. C'est l'erreur la plus fréquente le jour J.
- La séquence officielle est : `kubeadm upgrade plan` → upgrade du binaire `kubeadm` (paquet OS) → `kubeadm upgrade apply` → upgrade de `kubelet`/`kubectl` → restart du kubelet. Le drain du control-plane est recommandé mais souvent dispensé à l'examen pour gagner du temps ; l'énoncé ne le demande pas ici.
- Le manifest `kubeadm upgrade apply` met à jour les manifests statiques du control-plane (apiserver, etcd, scheduler, controller-manager) automatiquement.
- Le worker reste en 1.30 dans cet exercice ; dans un vrai upgrade on répéterait les étapes 2-4 avec `kubeadm upgrade node` sur chaque worker.
- Vérification finale attendue : `kubectl get nodes` montre `master` (control-plane) en `v1.31.x` et `Ready`.

---

## Problème 5 — Déploiement, limites et planification

```bash
kubectl create namespace prod
kubectl create deployment api \
  --image=nginx:1.25 --replicas=3 -n prod
kubectl set resources deployment/api -n prod \
  --requests=cpu=250m,memory=256Mi \
  --limits=cpu=500m,memory=512Mi
```

Puis pour l'affinité de nœud (à faire en éditant ou en repartant d'un YAML) :

```bash
kubectl edit deployment api -n prod
```

```yaml
spec:
  template:
    spec:
      nodeSelector:
        disk: ssd
```

Vérification et déblocage éventuel :

```bash
kubectl get deploy api -n prod
kubectl get pods -n prod -o wide
# Si les Pods restent Pending (aucun nœud disk=ssd) :
kubectl label node <node-name> disk=ssd
kubectl get pods -n prod
```

**Explications :**
- `kubectl set resources` modifie requests/limits sans réécrire le YAML ; c'est la méthode la plus rapide le jour J.
- `nodeSelector` est la forme simple d'ordonnancement contraint : tous les Pods du template ne seront programmés que sur des nœuds portant exactement le label `disk=ssd`. Une `nodeAffinity` avec `requiredDuringSchedulingIgnoredDuringExecution` serait équivalente mais plus verbeuse.
- Le piège classique : après avoir ajouté le `nodeSelector`, les Pods passent en `Pending` si **aucun** nœud ne porte le label. L'étape 5 de l'énoncé vérifie justement que vous savez diagnostiquer un `Pending` (`kubectl describe pod` → `node(s) didn't match Pod's node affinity/selector`) et corriger côté cluster (ajout du label) sans tricher sur le Deployment.
- Alternative rapide pour le label : `kubectl label node node1 disk=ssd --overwrite`.

---

## Problème 6 — NetworkPolicy

```bash
kubectl create namespace restricted
kubectl run secure-pod -n restricted --image=nginx --port=80
kubectl run external-pod -n restricted --image=nginx --port=80
```

`deny-all.yaml` :

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: restricted
spec:
  podSelector: {}          # tous les Pods du namespace
  policyTypes:
  - Ingress
  ingress: []              # aucun flux entrant autorisé
```

`allow-from-external.yaml` :

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-external
  namespace: restricted
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: external
```

```bash
kubectl apply -f deny-all.yaml -f allow-from-external.yaml
kubectl label pod external-pod -n restricted app=external

SECURE_IP=$(kubectl get pod secure-pod -n restricted -o jsonpath='{.status.podIP}')

# Test depuis external-pod (doit réussir : HTTP 200)
kubectl exec -n restricted external-pod -- curl -s --max-time 5 -o /dev/null -w "%{http_code}\n" http://$SECURE_IP

# Test depuis un Pod sans le label (doit échouer : timeout)
kubectl run no-label -n restricted --image=nginx --restart=Never
kubectl wait --for=condition=Ready pod/no-label -n restricted --timeout=120s
kubectl exec -n restricted no-label -- curl -s --max-time 5 -o /dev/null -w "%{http_code}\n" http://$SECURE_IP
kubectl delete pod no-label -n restricted
```

**Explications :**
- Une NetworkPolicy vide d'`ingress` (`ingress: []`) avec `podSelector: {}` est le motif canonique « deny all ingress » : dès qu'un Pod est ciblé par au moins une NetworkPolicy, tout ce qui n'est pas explicitement autorisé est refusé (mode deny-by-default).
- Dans `allow-from-external`, le `podSelector` du bloc `from` **dans le même namespace** sélectionne uniquement les Pods labellisés `app=external` du namespace `restricted`. Pour cibler un autre namespace il faudrait un `namespaceSelector`.
- Les tests passent par l'**IP du Pod** : un Pod sans Service n'est pas résolvable par son nom (`curl http://secure-pod` échoue en DNS, pas en policy). De plus, l'image `nginx` récente ne contient pas `wget` mais contient `curl` — le `--max-time` fait apparaître le refus comme un timeout (exit 28), signature d'un trafic droppé.
- Sur le cluster EKS de formation (VPC CNI), l'application des NetworkPolicies a bien été vérifiée en pratique : 200 avec le label, timeout sans.

---

## Problème 7 — Exposition d'une application (Service + Ingress)

```bash
kubectl create namespace ing-internal
kubectl create deployment hello -n ing-internal \
  --image=nginx --replicas=2 --port=80
kubectl expose deployment hello -n ing-internal \
  --name=hello-svc --port=80 --target-port=80
```

`ingress.yaml` :

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: hello-ingress
  namespace: ing-internal
spec:
  rules:
  - host: hello.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: hello-svc
            port:
              number: 80
```

```bash
kubectl apply -f ingress.yaml
kubectl get ingress -n ing-internal      # une ADDRESS doit apparaître

# Test (IP de l'Ingress vue ci-dessus)
curl -H "Host: hello.example.com" http://<INGRESS-IP>/
```

**Explications :**
- `expose deployment` crée le Service ClusterIP (type par défaut) avec un selector qui cible automatiquement les Pods du Deployment via leurs labels — le piège classique du mauvais selector est ainsi évité.
- L'Ingress doit être dans le **même namespace** que le Service ciblé (contrainte de l'API Ingress : `backend.service` est résolu dans le namespace de l'Ingress).
- `pathType: Prefix` est obligatoire depuis k8s 1.19 (API `networking.k8s.io/v1`).
- Une `ADDRESS` vide sur `kubectl get ingress` indique que le contrôleur Ingress n'est pas prêt ou absent ; dans ce cas vérifiez le contrôleur installé sur le cluster (`kubectl get ingressclass`) avant de conclure. Sur le cluster de formation, la classe `traefik` (par défaut) est installée et l'Ingress reçoit une adresse ELB : le curl de test renvoie 200.

---

## Problème 8 — Stockage (PV / PVC)

`pv.yaml` :

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pv-log
spec:
  capacity:
    storage: 1Gi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: /data/log
```

`pvc.yaml` :

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pvc-log
  namespace: data
spec:
  accessModes:
  - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: ""
```

`pod.yaml` :

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: logger
  namespace: data
spec:
  containers:
  - name: logger
    image: busybox
    command: ["sh", "-c", "while true; do date >> /logs/app.log; sleep 5; done"]
    volumeMounts:
    - name: log-volume
      mountPath: /logs
  volumes:
  - name: log-volume
    persistentVolumeClaim:
      claimName: pvc-log
```

```bash
kubectl create namespace data
kubectl apply -f pv.yaml -f pvc.yaml -f pod.yaml

kubectl get pvc -n data          # STATUS: Bound
kubectl exec -n data logger -- tail -5 /logs/app.log
```

**Explications :**
- `storageClassName: ""` sur le PVC est **essentiel** : sans lui, un StorageClass par défaut pourrait provisionner dynamiquement un autre volume au lieu de se lier au `pv-log` statique. Une chaîne vide signifie « je veux un PV statique sans classe ».
- La liaison PV/PVC exige que capacité et accessModes soient compatibles (ici `1Gi` + `ReadWriteOnce` des deux côtés).
- `persistentVolumeReclaimPolicy: Retain` est une bonne pratique d'examen : les données survivent à la suppression du PVC (l'attente n'est pas obligatoire ici, mais souvent demandée).
- Le test final (`tail`) prouve que le montage fonctionne réellement, pas seulement que le PVC est `Bound`.

---

## Problème 9 — Dépannage d'application

**1. CrashLoopBackOff sur `web-app` :**

```bash
kubectl get pod web-app -n broken
kubectl logs web-app -n broken --previous    # ou kubectl logs --tail=50
kubectl get pod web-app -n broken -o yaml
```

Le manifest contient une commande invalide (ex. `command: ["nginx-start-wrong"]`). Le diagnostic passe par les logs :

```bash
kubectl logs web-app -n broken --previous    # ou kubectl logs --tail=50
kubectl describe pod web-app -n broken
```

⚠️ `command` est un champ **immuable** d'un Pod existant : ni `kubectl edit` ni `kubectl apply` ne passeront (l'API renvoie `pod updates may not change fields other than ...image...`). Il faut supprimer puis recréer le Pod avec le manifest corrigé :

```bash
kubectl delete pod web-app -n broken
kubectl apply -f web-fixed.yaml      # manifest avec command: ["nginx", "-g", "daemon off;"]
```

```yaml
command: ["nginx", "-g", "daemon off;"]
```

Attention aux deux pièges vérifiés en pratique : `command: ["nginx"]` seul fait finir le Pod en `Completed` (nginx se démonte en daemon, PID 1 sort) — il faut impérativement `daemon off;`. Et si vous partez d'un `kubectl get -o yaml` pour recréer, retirez les champs générés par le serveur (`status`, `uid`, `resourceVersion`, `creationTimestamp`...) sinon la création est rejetée.

**2. ImagePullBackOff sur `api-app` :**

```bash
kubectl get pod api-app -n broken
kubectl describe pod api-app -n broken | grep -A5 -i image
kubectl set image pod/api-app -n broken api=nginx:latest
```

`image` est le seul champ de spec modifiable à chaud sur un Pod : `kubectl set image pod/...` corrige le Pod **sans suppression** (l'énoncé l'exige). Vérifiez avec `kubectl get pod api-app -n broken -w` qu'il passe en `Running`.

**3. Service sans réponse pour `svc-app` :**

```bash
kubectl get endpoints svc-svc -n broken    # endpoints vides = selector incompatible
kubectl get pod svc-app -n broken --show-labels
kubectl get svc svc-svc -n broken -o yaml | grep -A3 selector
kubectl edit svc svc-svc -n broken         # aligner le selector sur les labels des Pods
```

```yaml
selector:
  app: svc-app
```

Vérification :

```bash
kubectl get endpoints svc-svc -n broken     # une IP de Pod apparaît
kubectl run tmp -n broken --rm -it --image=busybox --restart=Never -- wget -qO- --timeout=3 http://svc-svc
```

**Explications :**
- Méthodologie de troubleshooting d'application (domaine le plus lourd à l'examen CKA) : statut du Pod (`get`) → logs actuels et précédents (`logs --previous` est crucial pour un CrashLoop) → `describe` (events) → correction. `CrashLoopBackOff`/`RunContainerError` = le conteneur démarre puis plante ; `ImagePullBackOff` = impossible de télécharger l'image (nom, tag ou secret de registry).
- L'étape 2 a été validée en pratique : `kubectl set image pod/api-app -n broken api=nginx:latest` corrige le Pod en place, il repasse en `Running` sans suppression.
- Pour le Service : des Endpoints **vides** (`<none>`) signifient que le `selector` du Service ne correspond à aucun Pod (validé : `kubectl patch svc` sur le selector remplit les endpoints immédiatement). Vérifiez toujours `--show-labels` d'un côté, `selector` de l'autre. Un Service qui répond mais avec `Connection refused` a des endpoints mais un mauvais `targetPort` ; un Service qui timeout n'a aucun endpoint.

---

## Problème 10 — Secrets, ConfigMaps et jsonpath

```bash
kubectl create namespace cfg

kubectl create secret generic db-secret -n cfg \
  --from-literal=DB_USER=admin --from-literal=DB_PASS=s3cr3t

kubectl create configmap app-config -n cfg --from-literal=APP_MODE=production
```

`pod.yaml` :

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: conf-pod
  namespace: cfg
spec:
  containers:
  - name: app
    image: busybox
    command: ["sleep", "3600"]
    env:
    - name: DB_USER
      valueFrom:
        secretKeyRef:
          name: db-secret
          key: DB_USER
    - name: DB_PASS
      valueFrom:
        secretKeyRef:
          name: db-secret
          key: DB_PASS
    - name: APP_MODE
      valueFrom:
        configMapKeyRef:
          name: app-config
          key: APP_MODE
    volumeMounts:
    - name: config-volume
      mountPath: /etc/app
  volumes:
  - name: config-volume
    configMap:
      name: app-config
```

```bash
kubectl apply -f pod.yaml

# Vérifications
kubectl exec -n cfg conf-pod -- env | grep -E 'DB_|APP_MODE'
kubectl exec -n cfg conf-pod -- cat /etc/app/APP_MODE
```

**Explications :**
- `--from-literal` est la façon la plus rapide de créer Secret/ConfigMap depuis la CLI (l'examen n'autorise pas de coller du YAML au clavier d'un collègue...). Le Secret de type `Opaque` est le type par défaut pour `generic`.
- Les trois mécanismes attendus : `secretKeyRef` (variables d'environnement depuis Secret), `configMapKeyRef` (depuis ConfigMap), et le montage `configMap` en volume (chaque clé devient un fichier au point de montage).
- La même clé montée deux fois (env + volume) est parfaitement valide et fréquente en examen.

**5. jsonpath — liste triée des Pods :**

```bash
kubectl get pods -A -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | sort | paste -sd,
```

ou en une seule commande avec tri côté kubectl :

```bash
kubectl get pods -A --sort-by=.metadata.name \
  -o custom-columns=NAME:.metadata.name --no-headers \
  | paste -sd,
```

**Explications :**
- jsonpath `kustomize`-style de kubectl : `{range .items[*]}` itère sur les Pods ; `{"\n"}` insère un saut de ligne pour permettre le `sort` externe (kubectl ne trie pas en jsonpath, d'où le `sort | paste -sd,` qui colle les lignes séparées par des virgules).
- `paste -sd,` est l'outil Unix standard pour joindre des lignes avec un séparateur — à connaître car la sortie « une seule ligne, séparée par des virgules » est une question récurrente.
- Alternative acceptée : `kubectl get pods -A -o custom-columns=...` avec `--sort-by`, le résultat final (noms triés, une ligne, séparés par des virgules) est ce qui est noté.

---

## Barème de correction

| Problème | Domaine CKA | Poids |
|---|---|---|
| 1 — RBAC | Sécurité / RBAC | 10 % |
| 2 — Drain / uncordon | Maintenance cluster | 10 % |
| 3 — etcd backup/restore | Cluster architecture | 15 % |
| 4 — Upgrade kubeadm | Cluster architecture | 10 % |
| 5 — Deployment + scheduling | Workloads & Scheduling | 10 % |
| 6 — NetworkPolicy | Services & Networking | 10 % |
| 7 — Service + Ingress | Services & Networking | 10 % |
| 8 — PV/PVC | Storage | 10 % |
| 9 — Troubleshooting apps | Troubleshooting | 10 % |
| 10 — Secrets/CM + jsonpath | Configuration | 5 % |

**≥ 70 points : prêt pour l'examen.** Si un domaine est systématiquement raté, reprenez le TP correspondant (W33-W35 pour RBAC/etcd, W12-W13 pour le scheduling, W22 pour les NetworkPolicies, W25-W26 pour les Services, W29-W30 pour le stockage, W37-W38 pour le troubleshooting).
