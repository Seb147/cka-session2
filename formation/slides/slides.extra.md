
---
hideInToc: true
---

### Setup requirements

Cluster local **k3s** (script `install-k3s.sh` à la racine du repo) — k3s embarque Traefik, metrics-server, local-path provisioner et le contrôleur NetworkPolicy (kube-router), donc les NetworkPolicies sont supportées :

```
curl -sfL https://get.k3s.io | sudo INSTALL_K3S_CHANNEL=stable sh -s - --write-kubeconfig-mode 644

# kubeconfig pour l'utilisateur courant
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $USER:$USER ~/.kube/config
export KUBECONFIG=~/.kube/config

kubectl get nodes

alias kubectl=kubectl
source <(kubectl completion bash)

mkdir verification_script
cd verification_script

vim gpod.sh
chmod +x gpod.sh
./gpod.sh


sudo apt-get update -y
sudo apt-get install -y figlet
```

### Workshops

---
hideInToc: true
---

#### W1: Pods

> **Concept** — A Pod is the smallest deployable unit in Kubernetes: one or more containers sharing network, storage and lifecycle. It is the object everything else builds on.

> **Challenges** — Image names must be exact (ErrImagePull/ImagePullBackOff), pods are disposable (never "fix" one in place, replace it), and debugging requires `describe`, `logs` and `-o wide`. Imperative (`kubectl run`) vs declarative (YAML + `apply`) workflows must both be mastered.

* Create Pod with image busybox
* Delete pod 
* Force delete pod
* Create pod oregan with image lighttpd-wrong FILE CREATION ==> kubectl apply -f file.yaml  (état attendu : ErrImagePull/ImagePullBackOff — avec des majuscules type `lighttpdWRONG`, l'état est `InvalidImageName`)
* Change image from lighttpd-wrong to httpd (l'image `lighttpd` seule n'existe pas sur Docker Hub)
  * How many pods do we have now ? ==> kubectl get pods
  * Which nodes are the pods on ? ==> kubectl get pods -o wide

---
hideInToc: true
---

#### W2: SecurityContext

> **Concept** — A SecurityContext controls the security settings of a pod or container: UID/GID (`runAsUser`), Linux capabilities, privileged mode, filesystem permissions.

> **Challenges** — Applying the principle of least privilege: containers should not run as root. Pod-level settings apply to all containers, container-level ones override them (and some options, like capabilities, exist only at container level). Verifying the effective identity requires reading `ps aux` / `/proc` inside the container.

Créer un pod hello qui execute une commande " tail -f /dev/null " avec le user 1010

comment decouvrir quel user à executer quel process ? ==> kubectl exec -it hello -- ps aux

ajouter le runAsUser au niveau du container 

quelle user est en train de faire touner le process ?

ajouter capabilities "SYS_TIME"

---
hideInToc: true
---

#### W3: multi-container pod & init pod

> **Concept** — Pods can host several cooperating containers (sidecar pattern) and special init containers that run sequentially before the application containers start — ideal for waiting on dependencies, seeding config or pre-loading data.

> **Challenges** — Init containers must all complete successfully or the app containers never start (pod stuck in `Init:Error`/`Init:CrashLoopBackOff`). All containers in a pod share IP and ports (port conflicts), and each container has its own logs (`kubectl logs -c`).

Créer un pod multi-container avec un init pod .

Nom du pod : w3test  (minuscules obligatoires : RFC 1123)

Init pod :

Nom du Conteneur : init-myservice
image : busybox
command : sleep 2

Nom du Conteneur 1 : cerise
Image du Conteneur 1 : ubuntu

Nom du Conteneur 2 : rubis
Image du Conteneur 2 : postgres  (+ env POSTGRES_PASSWORD, sinon le conteneur s'arrête en erreur et READY reste à 1/2)

---
hideInToc: true
---

#### W4: Pod logging

> **Concept** — Kubernetes exposes container stdout/stderr through `kubectl logs`, and live CPU/memory usage through `kubectl top` (pods and nodes).

> **Challenges** — Logs disappear with the pod (need a log aggregator in production); `--previous` retrieves the logs of a crashed container instance; `kubectl top` silently fails without metrics-server installed. Log insight is the first tool of every troubleshooting session.

kubectl logs -f log-generator

kubectl top pod
kubectl top nodes


---
hideInToc: true
---

#### W5: ReplicaSet

> **Concept** — A ReplicaSet maintains a constant number of identical pods through a label selector: delete a pod and a replacement appears; scale the spec and pods are added or removed.

> **Challenges** — The selector must match the pod template labels (creation is rejected otherwise); scaling can be done imperatively (`kubectl scale`), by editing, or by updating the YAML; deleting the ReplicaSet deletes all its owned pods (ownership/garbage collection model).

créer un replicaset avec 3 replicas avec un image nginx
scale replicaset up to 5 using "kubectl scale replicaset"
scale replicaset down to 2 using "kubectl edit replicaset"
delete one pod
how many pod exists ?
delete replicaset 
how many pod exists ?


---
hideInToc: true
---

#### W6: Deployments 

> **Concept** — A Deployment manages ReplicaSets for you and adds declarative updates: rollouts, revision history and rollbacks. It is the standard way to run stateless workloads.

> **Challenges** — Understanding the ownership chain (Deployment → ReplicaSet → Pods) and the cascade of deletions; generating manifests with `--dry-run=client -o yaml`; a Deployment does nothing without a correct selector/template match. Its rollout capabilities are detailed in W18.

Créer un deployment avec 2 méthode "fichier" et "commande".
nom du deployment : myfirstdeployment
image busybox
replicas 3

how many pods ? why ?
delete pod ==> what happen ?
delete deployement 


kubectl create deployment myfirstdeployment --image=busybox --replicas=3 --dry-run=client -o yaml > my-first-deployment.yaml

Attention : busybox sans `command` persistante (`sleep 3600`) se termine immédiatement (crash-loop) — ajoutez la commande dans le template du YAML généré.
De plus, appliquer le YAML déclaratif après le `create` impératif échoue (`spec.selector: field is immutable`) : supprimez d'abord le deployment.


---
hideInToc: true
---

#### W7: Namespaces

> **Concept** — Namespaces split a single cluster into virtual sub-clusters: scoping resource names, RBAC policies and quotas. `default`, `kube-system`, `kube-public` and `kube-node-lease` exist out of the box.

> **Challenges** — Forgetting that kubectl is namespace-scoped (a missing pod is often just in another namespace); switching namespace via the context (`kubectl config set-context --current --namespace=...`); deleting a namespace deletes **everything** inside it. Some resources (nodes, PVs) are cluster-scoped and live outside namespaces.

Créer un namespace: `kubectl create namespace <name>`
Changer de namespace: `kubectl config set-context --current --namespace=<name>`
Lister les namespaces: `kubectl get namespaces`
Supprimer un namespace: `kubectl delete namespaces <name>`

---
hideInToc: true
---

#### W8: Configmaps & Secrets

> **Concept** — ConfigMaps decouple configuration from images (single keys via `valueFrom` or the whole map via `envFrom`); Secrets do the same for sensitive data.

> **Challenges** — Choosing between injecting one key vs the full map; environment variables are set at container start (changes require a pod restart, unlike mounted volumes); Secret data is only base64-encoded — not encrypted — and access to it must be restricted by RBAC; a missing key produces `CreateContainerConfigError`.

1/Créez une ConfigMap nommée single-value-config avec les éléments suivants:
app_name : MyApp
version : 1.0.0
Créez un Pod qui utilise uniquement la valeur app_name de la single-value-config comme une variable d'environnement.
À l'intérieur du Pod, exécutez une commande pour afficher la valeur de la variable d'environnement app_name et vérifiez qu'elle correspond à la valeur configurée dans la ConfigMap.

kubectl logs pod/mypod mycontainer

2/Créez une ConfigMap nommée full-config avec les éléments suivants: AVEC LES LIGNES DE COMMANDES

database_url : http://database.example.com
api_endpoint : http://api.example.com/v1
retry_times : 5

Créez un Pod qui monte et utilise l'intégralité de la ConfigMap full-config en tant que variables d'environnement.

À l'intérieur du Pod, exécutez une commande pour lister toutes les variables d'environnement et vérifiez que toutes les valeurs de la ConfigMap sont présentes et correctement configurées.

kubectl exec -it full-config-pod -- /bin/sh
env

3/ Créer un Secret
Utilisez la commande kubectl create secret pour créer un Secret qui stocke un nom d'utilisateur et un mot de passe.
Créer un Pod qui utilise le Secret
Créez un fichier YAML pour un Pod qui va utiliser les valeurs du Secret comme variables d'environnement.

kubectl exec -it secret-pod -- /bin/sh
env | grep SECRET

---
hideInToc: true
---

#### W9: ServiceAccount

> **Concept** — A ServiceAccount is the identity of a workload: pods use its token to authenticate to the Kubernetes API, and RBAC rules grant it permissions.

> **Challenges** — Pods automatically mount the `default` ServiceAccount token — disable it (`automountServiceAccountToken: false`) when the app does not need API access (least privilege); granting permissions requires a Role + RoleBinding; authentication is not authorization: a valid token without bindings gets `403 Forbidden`.

1/Créez un nouveau serviceAccount nommé mon-serviceaccount.
Vérifiez que le serviceAccount a été correctement créé en listant tous les serviceAccounts dans le cluster.

2/Créez un rôle qui a la permission de lister les pods dans le namespace default.
Liez ce rôle au serviceAccount que vous avez créé précédemment en utilisant un RoleBinding.

3/Créez un nouveau pod qui utilise mon-serviceaccount.
Assurez-vous que le pod fonctionne correctement et que le serviceAccount est correctement configuré.

4/Modifiez la configuration du pod que vous avez créé pour désactiver l'automontage du token du serviceAccount par défaut en utilisant l'option automountServiceAccountToken: false.
Vérifiez que le token du serviceAccount par défaut n'est pas monté dans le pod.

Quelle est l'utilité d'un serviceAccount dans Kubernetes?
Un serviceAccount dans Kubernetes fournit une identité aux processus qui s'exécutent dans un Pod, permettant au Pod de communiquer et d'interagir avec les API de Kubernetes.

Comment un serviceAccount est-il différent d'un utilisateur normal?
Un serviceAccount est destiné à être utilisé par des services et des applications s'exécutant dans un cluster Kubernetes, tandis qu'un utilisateur normal est principalement destiné à être utilisé par des humains ou des clients extérieurs au cluster.

Pourquoi pourrait-on vouloir désactiver le serviceAccount par défaut dans un pod?
Désactiver le serviceAccount par défaut dans un Pod peut être utile pour des raisons de sécurité, pour s‘assurer qu’un Pod n’a pas accès aux API de Kubernetes avec des privilèges plus élevés que nécessaires. Cela suit le principe de moindre privilège.

---
hideInToc: true
---

#### W10: Manual Scheduling

> **Concept** — Normally kube-scheduler places pods on nodes; setting `nodeName` directly in the pod spec bypasses the scheduler entirely — the kubelet runs the pod where you said.

> **Challenges** — No feasibility checks are performed (resources, taints, affinity are ignored); `nodeName` cannot be edited on a running pod (delete & recreate, or use the bind API); in practice it is used for static-like placements, bootstrap pods and CKA exam scenarios.

1/ planfier un pod sur le noeud worker1
nom du pod : manual pod
image : nginx
nom du noeud : worker1

(sur le cluster local single-node, le seul nœud est `pc-seb` : un pod `nodeName: worker1` reste Pending — c'est le comportement attendu, le scheduler est contourné)

---
hideInToc: true
---

#### W11: Resource Requirements

> **Concept** — `requests` are what the scheduler reserves to place a pod; `limits` are the maximum a container may consume. They drive scheduling, node capacity accounting and QoS classes (Guaranteed, Burstable, BestEffort).

> **Challenges** — CPU over limit is throttled, but memory over limit kills the container (OOMKilled); a pod whose requests fit no node stays Pending (`Insufficient cpu/memory`); requests must be set for HPA to work (W42); right-sizing requests is a constant trade-off between waste and starvation.

1/Configurez les demandes de ressources dans un pod :

Pour le CPU, configurez une demande de 100m (100 CPU).
Pour la mémoire, configurez une demande de 256Mi (256 MiB).


---
hideInToc: true
---

#### W12: Taints and Tolerations

> **Concept** — Taints repel pods from nodes; a matching toleration in the pod spec allows it to be scheduled on the tainted node. Used to dedicate nodes to special workloads (GPU, control-plane).

> **Challenges** — Three effects to master: `NoSchedule`, `PreferNoSchedule`, `NoExecute` (evicts running pods too); taints **repel** but never attract — to force a pod onto a node you still need `nodeSelector`/`affinity`; toleration must match key, value, operator and effect exactly.

1/appliquer une taint à ce nœud en utilisant les lignes de commande

kubectl taint nodes node1 key=value:NoSchedule

(sur le cluster local : `kubectl taint nodes pc-seb key=value:NoSchedule` — retirer ensuite avec `kubectl taint nodes pc-seb key:NoSchedule-`)

kubectl describe node 

kubectl get pods -o wide

2/Scheduler le pod dans ce node 

kubectl describe pod mytoleratedpod -o wide

---
hideInToc: true
---

#### W13: Node Selector & Node Affinity

> **Concept** — Labels on nodes plus `nodeSelector` or node affinity rules steer pods toward matching nodes. Affinity adds rich expressions (`In`, `Exists`, weights) and required vs preferred constraints.

> **Challenges** — `required...` blocks scheduling entirely if no node matches (pod stays Pending); `preferred...` is only a hint; `IgnoredDuringExecution` means later label changes never move running pods; taints repel, affinity attracts — real placement policies often combine both.

Node Selector

1/Labellisation des Nœuds

`kubectl label nodes <node-name> disktype=ssd`

2/Configuration du Pod

Dans le fichier de configuration du pod, spécifiez le label à sélectionner.

Le pod ‘mypod’ sera programmé pour s’exécuter uniquement sur les nœuds avec le label disktype=ssd.


Node Affinity:

1/créer un pod avec une regle d’affiinité de noeud 

2/Créer un pod avec une d’affinité exist !!!

`kubectl label nodes <node-name> environment`


---
hideInToc: true
---

#### W14: Readiness and Liveness Probes

> **Concept** — Probes let the platform observe container health: readiness controls whether the pod receives traffic (Service endpoints), liveness controls whether the container is restarted.

> **Challenges** — Confusing the two semantics (failing readiness = removed from Service, no restart; failing liveness = container killed and restarted); badly tuned probes cause restart storms or mask outages; types (`httpGet`, `exec`, `tcpSocket`) and timings (`initialDelaySeconds`, `periodSeconds`, `failureThreshold`) must match the application's real startup time.

1/Configurer un readiness probe pour un pod avec :
image : busybox  (l'ancien registre k8s.gcr.io est déprécié et illisible par containerd ≥ 2.1)
name: readiness-demo-container

kubectl describe pod readiness-demo

2/Déployez un Pod dans un cluster Kubernetes qui exécute un conteneur basé sur l’image nginx. 
Configurez une sonde de vivacité pour redémarrer le conteneur si le serveur Nginx ne répond pas sur le port 80.

---
hideInToc: true
---

#### W15: Labels Selector Annotations

> **Concept** — Labels are identifying key/value pairs powering selection everywhere (Services, ReplicaSets, deployments filters, network policies). Annotations carry non-identifying metadata for tools and humans.

> **Challenges** — Controllers reject manifests whose selector does not match the pod template; modifying an existing label requires `--overwrite`; labels must follow a strict syntax (63 chars, alphanumeric + `-_.`) while annotations accept anything; selectors are also the basis of `-l` filtering in the exam.

1/Créez un pod nommé mypod avec l’image nginx et attribuez-lui les labels suivants :

app=web
env=development

kubectl run mypod --image=nginx --labels=app=web,env=development

2/Utiliser des Sélecteurs pour Filtrer les Pods
Utilisez une commande kubectl pour lister tous les pods qui ont le label app=web.

kubectl get pods -l app=web

3/ Modifier des Labels
Modifiez le label env=development du pod mypod pour env=production, puis listez les pods avec env=production.

kubectl label pods mypod env=production --overwrite
kubectl get pods -l env=production

4/Utiliser des Labels et Sélecteurs dans une Configuration YAML

Créez un fichier YAML pour un ReplicaSet qui maintient trois replicas de pods avec l’image nginx, avec les labels suivants :

app=nginx
environment=production

---
hideInToc: true
---

#### W16: DaemonSets

> **Concept** — A DaemonSet runs exactly one pod replica per node (or per matching node subset) — the pattern for agents: log collectors, monitoring daemons, CNI plugins, kube-proxy itself.

> **Challenges** — No `replicas` field: scaling follows the node lifecycle automatically (new node = new pod); DaemonSet pods need tolerations to run on control-plane nodes; updates roll out per node (`maxUnavailable`) and a broken agent template can break every node at once.

Déployer un agent de surveillance qui Ecrit le nom du nœud sur lequel il est déployé toutes les 5 secondes.
Image Busybox

Après le déploiement, vérifiez que le DaemonSet a bien été déployé sur chaque nœud en utilisant "kubectl get pods -o wide".

---
hideInToc: true
---

#### W17: Static Pod

> **Concept** — Static pods are managed directly by the kubelet from manifest files in `--pod-manifest-path` (usually `/etc/kubernetes/manifests`), with no scheduler and no controller. The whole control plane runs this way.

> **Challenges** — The API server only mirrors a read-only copy (name suffixed with the node name); deleting the pod via kubectl does nothing while the file exists — edit or remove the file on the node; no Deployments/ReplicaSets/owner references are possible.

Créer un static pod nginx sur node Worker2
vérifier cela.

(k3s : les manifests static pods sont dans /var/lib/rancher/k3s/server/manifests, écriture root — les composants k3s ne sont PAS des static pods)


---
hideInToc: true
---

#### W18: Rolling updates & Rollbacks in deployment

> **Concept** — Deployments version every change as a revision. `RollingUpdate` (default: 25% maxSurge/maxUnavailable) replaces pods progressively with zero downtime; `Recreate` kills everything first; `rollout undo` restores any previous revision.

> **Challenges** — Choosing between availability (`RollingUpdate`) and clean cutover (`Recreate`); observing progress with `rollout status`/`history`; undoing to the previous revision vs a specific one (`--to-revision`); a bad image means stuck pods (`ImagePullBackOff`) that block the rollout — know `kubectl rollout pause/resume`.

1/Création du déploiement webapp avec l’image nginx:1.19
kubectl create deployment webapp --image=nginx:1.19 --replicas 10



2/Vérification du déploiement
kubectl get deployments

3/Description du déploiement pour obtenir plus de détails
c’est quoi la strategie par default ????
kubectl describe deployment webapp

StrategyType:           RollingUpdate
MinReadySeconds:        0
RollingUpdateStrategy:  25% max unavailable, 25% max surge



4/Mise à Jour du Déploiement avec le fichier en modifiant la strategie à recreate
Modification du fichier de déploiement image: nginx:1.20
kubectl apply -f deployment.yaml

type: Recreate

4/Mise à Jour du Déploiement avec les ligne de commandes
kubectl set image deployment/webapp nginx=nginx:1.21

(le conteneur créé par `create deployment --image=nginx:1.19` s'appelle `nginx`, pas `webapp`)

5/Vérifier le statut du déploiement
kubectl rollout status deployment/webapp

6/Voir l’historique des révisions du déploiement
kubectl rollout history deployment/webapp

7/Rollback 
kubectl rollout undo deployment/webapp

8/Vérifier à nouveau le statut et l’historique du déploiement.
kubectl rollout status deployment/webapp
kubectl rollout history deployment/webapp

---
hideInToc: true
---

#### W19: Cluster upgrade

> **Concept** — Cluster upgrades follow a strict sequence: backup, drain, upgrade `kubeadm` on the control plane, `kubeadm upgrade apply`, then kubelet/kubectl per node, uncordon, repeat for workers.

> **Challenges** — One minor version at a time, no skips; version skew between kubelet and control plane must stay within supported limits; `kubectl drain` respects PDBs; an etcd backup before upgrading is the only true safety net; static pod manifests are regenerated by kubeadm — manual edits are lost.

(k3s : pas de kubeadm — mettre à jour le binaire via `curl -sfL https://get.k3s.io | INSTALL_K3S_CHANNEL=... sh` puis restart du service ; drain/uncordon restent identiques)

---
hideInToc: true
---

#### W20: How to issue a certificate for a user

> **Concept** — The CSR API (`certificates.k8s.io/v1`) lets you request X.509 certificates through the cluster: generate a key + CSR with openssl, submit a CertificateSigningRequest, approve it, and the cluster CA signs it.

> **Challenges** — The base64-encoded `spec.request` and correct `signerName`/`usages: client auth` must be right or the CSR is rejected; approval (RBAC-protected `certificatesigningrequests/approval`) precedes issuance by kube-controller-manager; the issued certificate then becomes a kubeconfig user credential (→ W21).

https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/#normal-user

---
hideInToc: true
---

#### W21: kubeConfig

> **Concept** — kubeconfig files hold three sections — clusters, users, contexts — and `kubectl` picks one context (cluster + user + namespace). Users can authenticate with certificates, tokens or exec plugins.

> **Challenges** — Multiple clusters/identities must coexist (`KUBECONFIG` can merge several files); `kubectl config set-cluster/set-credentials/set-context` build the file step by step; a valid certificate only authenticates — without RBAC bindings every call returns `403 Forbidden`.

une fois qu'on a créer un user à l'exercice précedent 
créer un cluster devops-cluster
créer un context avec le cluster devops-cluster
affecter le user à ce cluster à travers le context

faire kubectl get nodes 
kubectl get pods 

---
hideInToc: true
---

#### W22: NetworkPolicies

> **Concept** — NetworkPolicies filter pod traffic at L3/L4 (selectors on pods, namespaces, IPs; ingress/egress rules). Selecting a pod switches that direction to **deny-by-default**.

> **Challenges** — Enforcement depends on a CNI that supports policies (Calico, Cilium…) — otherwise rules exist but do nothing; egress rules must explicitly allow DNS or name resolution breaks; namespace and pod selectors combine in the `from` list (OR semantics); testing requires pods acting as clients (`kubectl exec` + wget/curl).

Step 1 :

Créer une application test à partir d'un deployment image nginx
créer une application client busybox (l'image nginx n'embarque pas wget)
créer un service test pour exposer le pod test
créer une networkPolicies pour DENY all traffic to an application TEST

Exécutez un shell dans le pod "client" : kubectl exec -it client -- sh.
Tentez de contacter le service : wget -O- test.
Le trafic doit être refusé : connection refused (k3s/kube-router) ou timeout selon le CNI.

Step 2 :

Créer une application apiserver à partir d'un pod image nginx --labels="app=bookstore,role=api"
limiter l'accès au apiserver uniquement aux pods qui ont le label app=bookstore
tester ça en créant un nouveau pod.
Attention : un pod sans Service n'a pas d'entrée DNS — tester par l'IP du pod apiserver.

Step 3 :

Créer une application nemmé web à partir d'une image nginx et exposer là

kubectl run web --namespace=default --image=nginx --labels="app=web" --expose --port=80

Crée un nouveau namespace dragon 

créer un pod dragon dans ce namespace et accéder au pod web 
(kubectl exec -it dragon --namespace=dragon -- curl http://web.default.svc.cluster.local:80)

limiter l'accés au pod web au pod existant dans le namespace default 

---
hideInToc: true
---

#### W23: Jobs

> **Concept** — A Job runs pods to **completion** (not forever): batch processing, migrations, one-off scripts. `completions` counts successful pods, `parallelism` bounds concurrency.

> **Challenges** — `restartPolicy` must be `OnFailure` or `Never` (never `Always`); flaky workloads need `backoffLimit` or the Job dies with `BackoffLimitExceeded`; completed pods linger and should use `ttlSecondsAfterFinished`; distinguishing Job failures from pod failures in logs is a classic exam trap.

Créer un job random-failure-job
image busybox
command "exit $(($RANDOM % 2))"

completions: 3
parallelism: 3

restartPolicy: OnFailure

---
hideInToc: true
---

#### W24: CronJobs

> **Concept** — A CronJob creates Jobs on a cron schedule (`* * * * *` = every minute). It wraps the Job semantics of W23 with time-based triggering.

> **Challenges** — Missed schedules while the controller is down (`startingDeadlineSeconds`, >100 missed = alert + stop); `concurrencyPolicy` (Allow/Forbid/Replace) decides what happens when runs overlap; schedules are in the controller's timezone; suspend/resume via `spec.suspend`.

schedule run every minute

Créer un Cronjob random-failure-job
image busybox
command "'sh', '-c', 'echo Hello Kubernetes! && sleep 30'"

completions: 3
parallelism: 3

restartPolicy: OnFailure

---
hideInToc: true
---

#### W25: Services

> **Concept** — A Service gives a stable virtual IP + DNS name in front of a changing set of pods, selected by labels; kube-proxy programs the load-balancing rules. Types: ClusterIP (default), NodePort, LoadBalancer.

> **Challenges** — Endpoints only include **Ready** pods matching the selector (readiness probes matter!); `port` (Service) vs `targetPort` (container) mismatch = connection refused; DNS names follow `<svc>.<namespace>.svc.cluster.local`; testing from inside the cluster needs a helper pod (curl/busybox).

1/Créer un pod nginx
2/Créer un service pour accéder au pod nginx

avec 2 methodes : 
avec les lignes des commandes et avec les fichiers yaml

3/Tester avec Curl

curl <adresse_ip_service>

4/Tester avec curlPod

kubectl exec -it curlpod -- /bin/sh
curl http://<service_ip>

---
hideInToc: true
---

#### W26: Ingress

> **Concept** — An Ingress is an L7 router: HTTP(S) routing rules by host and path to backend Services, with TLS termination. It requires an Ingress controller (NGINX, Traefik…) to do anything.

> **Challenges** — No controller = no ADDRESS and no traffic; `pathType` semantics (Prefix/Exact/ImplementationSpecific); `ingressClassName` selects the controller; testing relies on host headers or DNS pointing at the controller; NodePort/LoadBalancer Services remain the L4 alternatives.

# In tp6_resources/ folder
export USER=$(whoami)
# Replace n every YAML file
sed -i -re 's|\$\{USER\}|'${USER}'|g' *.yaml

kubectl create namespace training-${USER}

kubectl config set-context --current --namespace training-${USER}

kubectl create deployment training-${USER}-deploy --image=nginx

kubectl describe pod
curl http://<ip>

Avec la commande kubectl expose, créez votre premier service

kubectl expose deployment training-${USER}-deploy --port=80 --target-port=80

Cherchez l'IP de ce service kubectl get service ou kubectl describe service puis effectuez un curl sur cette IP

kubectl describe service
curl http://<ip>

Pour l'Ingress : utiliser `ingressClassName: traefik` sur k3s (Traefik est embarqué ; sur un cluster avec ingress-nginx, utiliser `nginx`).

---
hideInToc: true
---

#### W27: NetworkPolicies

> **Concept** — NetworkPolicy recipes are reusable patterns: deny-all, allow-from-labeled-pods, allow-from-namespace, etc. Recipe 02 limits traffic to an application by allowing only pods with a given label as ingress sources.

> **Challenges** — Composing selectors correctly: `podSelector` + `namespaceSelector` in the same `from` entry means **AND**, separate entries mean **OR**; egress policies must carve out DNS (UDP/TCP 53 to kube-dns); policies are additive — selecting a pod at all flips it to deny-by-default.

https://github.com/ahmetb/kubernetes-network-policy-recipes/blob/master/02-limit-traffic-to-an-application.md

---
hideInToc: true
---

#### W28: Volumes

> **Concept** — Pod volumes provide storage shared by containers: `emptyDir` (ephemeral, lives with the pod) and `hostPath` (a directory of the node's filesystem) are the two manual building blocks before PVC-based storage.

> **Challenges** — Lifetime semantics: `emptyDir` survives container restarts but dies with the pod; `hostPath` data stays on the node — a rescheduled pod loses it, and `type:` (`DirectoryOrCreate`…) guards against missing paths; hostPath is also a security risk (exposes host files) and hinders scheduling.

**hostPath**
créer un pod "pod-logger" avec image "busybox" avec Volume HostPath:"/var/log/conteneur-logs" et un Volume Mount:"/var/log"

executer ce script :

    - /bin/sh
    - -c
    - >
      while true; do
        date >> /var/log/conteneur-logger.log;
        sleep 1;
      done

Vérifiez les logs dans le répertoire sur votre machine hôte :
ls /var/log/conteneur-logs
cat /var/log/conteneur-logs/conteneur-logger.log

**emptyDir**

créer un pod "pod-mystere" avec image "nginx" avec mountPath:"/usr/share/nginx/html"
Assurez-vous que volume-cachette est bien attaché.

kubectl describe pod pod-mystere

---
hideInToc: true
---

#### W29: PersistentVolumes

> **Concept** — PV (cluster resource) and PVC (namespace request) decouple storage consumption from provisioning: a PVC binds to a PV with compatible access modes and capacity, then pods mount the claim.

> **Challenges** — Binding fails silently (PVC Pending) on access-mode or capacity mismatch — `ReadWriteOnce`/`ReadOnlyMany`/`ReadWriteMany` must match; the reclaim policy (`Retain`/`Delete`/deprecated `Recycle`) decides the fate of data after release; access modes are node-level, not pod-level.

1/Créer Persistent Volume avec les spécifications suivantes :
name : data
Stockage : 150Mi
accès : ReadWriteOnce  
Chemin : /pv/data
Policy : Retain

2/Créer Persistent Volume Claim avec les spécifications suivantes :

name : claim-data
Stockage : 50Mi
accès : ReadWriteMany
storageClassName: ""   (désactive la DefaultStorageClass : sinon provisionnement dynamique local-path au lieu de la liaison au PV pré-créé)


quel est l’etat du pv ? et du pvc? pourquoi ? ==> politique accès différent

3/Mettre à jour le mode d’accès de la revendication pour la lier au Volume Persistant (PV).

Supprimer et recréer le PVC.

4/Mettre à jour pod-logger du w28 pour remplacer hostPath par le PVC claim-data

c’est quoi Reclaim Policy?

La "Reclaim Policy" (politique de réclamation) définie sur un volume persistant (PV) 
dans Kubernetes détermine ce qui arrive aux données et au volume lui-même après qu'il a
été libéré d'une revendication persistante de volume (PVC). Les options incluent "Retain" (conserver), qui garde le PV et les données, 
"Delete" (supprimer), qui supprime le PV et les données, et "Recycle", qui est déprécié.

---
hideInToc: true
---

#### W30: StorageClass

> **Concept** — A StorageClass names a provisioner and parameters so PVCs can be **dynamically provisioned**: claim the class, and the volume is created on demand — no hand-made PVs.

> **Challenges** — A PVC only auto-binds when the class exists (or is the cluster default); `volumeBindingMode: WaitForFirstConsumer` delays provisioning until a pod is scheduled (right zone/node), vs `Immediate`; `allowVolumeExpansion` and `reclaimPolicy` are class-level settings that shape the whole storage lifecycle.

***Créer une StorageClass, un PersistentVolume, un PersistentVolumeClaim, et enfin, déployer un pod qui utilise ce PVC.***

1/Créer une StorageClass
Nom: meteo-sc
Provisioner: k8s.io/minikube-hostpath

2/Créer un PersistentVolume
Nom: meteo-pv
Taille: 1Gi
StorageClass: meteo-sc

3/Créer un PersistentVolumeClaim
Nom: meteo-pvc
Taille: 500Mi
StorageClass: meteo-sc

4/Créer un Pod
Nom: meteo-app
Image: nginx
Montez le PVC dans le pod au chemin: /usr/share/nginx/html

---
hideInToc: true
---

#### W31: StatefulSet

> **Concept** — A StatefulSet gives each replica a stable identity: predictable pod names (`mongodb-0…N`), stable DNS names via a headless Service, ordered deployment/scaling, and a dedicated PVC per replica through `volumeClaimTemplates`.

> **Challenges** — Requires a headless Service (`clusterIP: None`) for identity; operations are sequential and slower (one pod at a time by default); each replica keeps its own volume — scaling down does not delete PVCs; use only when identity/order/state matter, otherwise prefer a Deployment.

Créez un fichier YAML "mongodb-statefulset.yaml"
Créez un fichier mongodb-service.yaml pour définir le service

---
hideInToc: true
---

#### W32: KubeConfig

> **Concept** — A reminder of W21: everything kubectl knows — clusters, users, contexts — lives in the kubeconfig file(s). Mastering its structure is a prerequisite for multi-cluster and multi-user workflows.

> **Challenges** — Hand-editing vs `kubectl config` commands; merged KUBECONFIG files and precedence; context switching mistakes silently point kubectl at the wrong cluster — `kubectl config current-context` should be a reflex.

pas d’exercice

---
hideInToc: true
---

#### W33: RBAC

> **Concept** — RBAC grants verbs on resources: a Role (namespaced) or ClusterRole defines rules, RoleBinding/ClusterRoleBinding attach them to users, groups or ServiceAccounts.

> **Challenges** — `apiGroups` + `resources` + `verbs` must be exact (`get` ≠ `list` ≠ `watch`); scopes: Role vs ClusterRole, and the subtle case of a RoleBinding referencing a ClusterRole (restricts it to one namespace); `kubectl auth can-i --as <user>` is the verification and impersonation tool.

Créer un rôle qui permet de lister les pods dans un namespace spécifique.
Lister les rôles disponibles dans ce namespace.
Supprimer le rôle que vous avez créé.
Vérifier si un utilisateur spécifique peut lister des jobs dans un namespace donné.

kubectl auth can-i list jobs --as admin-user --namespace prod


---
hideInToc: true
---

#### W34: CluserRole

> **Concept** — ClusterRoles extend RBAC cluster-wide: permissions across all namespaces and access to cluster-scoped resources (nodes, PVs, CRDs). Referenced by a RoleBinding, they are reused as namespaced permissions.

> **Challenges** — Choosing the binding type on purpose: ClusterRoleBinding = everywhere, RoleBinding = only that namespace; building multi-verb, multi-namespace grants (`list` everywhere + `create/update/delete` in `production`); audit with `kubectl auth can-i` per namespace.

Vous êtes un administrateur Kubernetes et on vous a demandé de créer un ClusterRole qui permettrait à certains utilisateurs de lister les pods dans tous les namespaces, 
et de créer, mettre à jour et supprimer des pods dans un namespace spécifique nommé "production".

Étape 1: Créez un ClusterRole avec les permissions nécessaires.
Étape 2: Créez un ClusterRoleBinding pour attribuer ce rôle à un utilisateur spécifique.

---
hideInToc: true
---

#### W28bis: AdmissionControllers

> **Concept** — Admission controllers are API server plugins intercepting requests after authentication/authorization and before persistence: validating or mutating (NamespaceLifecycle, ResourceQuota, PodSecurity…).

> **Challenges** — They are configured in the kube-apiserver flags (`--enable-admission-plugins`, `--disable-admission-plugins`) — editing those args means touching the control plane and restarting it; a misconfigured flag can crash the API server (know how to revert via the static pod manifest); some plugins are always on by default in recent versions.

/etc/kubernetes/manifests/kube-apiserver.yaml

(kubeadm) vi /etc/kubernetes/manifests/kube-apiserver.yaml
(microk8s) vi /var/snap/microk8s/current/args/kube-apiserver
(k3s) éditer /etc/rancher/k3s/config.yaml (root) puis `systemctl restart k3s` :
  kube-apiserver-arg:
  - enable-admission-plugins=NamespaceLifecycle


ps aux | grep kube-apiserver

Plugins vérifiés actifs par défaut sur k3s : NamespaceLifecycle, ServiceAccount, DefaultStorageClass, ResourceQuota.

Étape 1: Activer l'Admission Controller NamespaceLifecycle

Ouvrez le fichier de configuration de l'API server. Le chemin pourrait ressembler à ceci :
/var/snap/microk8s/current/args/kube-apiserver
(k3s : /etc/rancher/k3s/config.yaml avec `kube-apiserver-arg: [enable-admission-plugins=NamespaceLifecycle]`)


Ajoutez la ligne suivante pour activer l'Admission Controller NamespaceLifecycle :
--enable-admission-plugins=NamespaceLifecycle


Redémarrez pour appliquer les changements :
microk8s stop && microk8s start
# k3s : sudo systemctl restart k3s


Étape 2: Tester l'Admission Controller NamespaceLifecycle

Créez un nouveau namespace :
kubectl create namespace test-namespace


Essayez de créer une nouvelle ressource dans ce namespace pendant qu'il est en cours de suppression :

kubectl delete namespace test-namespace --now
kubectl run nginx --image=nginx -n test-namespace

Observez l'erreur indiquant que vous ne pouvez pas créer une ressource dans un namespace en cours de suppression :
Error from server (Forbidden): pods "nginx" is forbidden: unable to create new content
in namespace test-namespace because it is being terminated

Étape 3: Désactiver l'Admission Controller NamespaceLifecycle

Retournez au fichier de configuration de l'API server et retirez la ligne ajoutée précédemment.
Redémarrez pour appliquer les changements :

microk8s stop && microk8s start
# k3s : sudo systemctl restart k3s


Étape 4: Réexécuter le test

Essayez de répéter l'étape 2 sans l'Admission Controller NamespaceLifecycle et observez les différences

Vous devriez avoir observé que l'Admission Controller NamespaceLifecycle empêche la création de nouvelles ressources dans des namespaces en cours de suppression.
En désactivant l'Admission Controller, vous avez pu voir comment le comportement a changé, permettant de créer des ressources même dans des namespaces en cours de suppression.

---
hideInToc: true
---

#### W35: Etcd Backup

> **Concept** — etcd holds the entire cluster state; a snapshot (`etcdctl snapshot save`) with the proper certs is the cluster backup, and `snapshot restore` rebuilds a data directory from it.

> **Challenges** — etcdctl needs the CA/server certificates and correct endpoint; restoring writes a **new** data dir and requires stopping the control plane and repointing `--data-dir` in the etcd manifest — the API server is down during the operation; without a recent snapshot, deleted objects are unrecoverable.

Créer 4 deployments avec 4 pod et image différentes et différents replicas dans le namespace test-backup :

kubectl create namespace test-backup

kubectl create deployment app1 --image=nginx:latest --replicas=2 -n test-backup
kubectl create deployment app2 --image=redis:alpine --replicas=3 -n test-backup
kubectl create deployment app3 --image=python:3.9 --replicas=4 -n test-backup
kubectl create deployment app4 --image=busybox --replicas=1 -n test-backup -- sleep 3600

Faire le backup dans un dossier créer à la racine qui s'appelle snapshots 

Effacer tout les deployments dans le namespace test-backup

faire un back à paritr de celui qui existe dans le dossier snapshots

(k3s : pas d'etcd — datastore sqlite/kine dans /var/lib/rancher/k3s/server/db ; équivalents root : `k3s etcd-snapshot save` / `k3s server --cluster-reset --cluster-reset-restore-path=<snap>`)

---
hideInToc: true
---

#### W36: JsonPath

> **Concept** — JSONPath templates (`-o jsonpath='{...}'`) extract any field from API objects — the scalpel of the CKA exam: pod names, node versions, container images, statuses.

> **Challenges** — Syntax traps: `items[*]` vs `items[0]`, `range…end` loops with `{"\n"}` separators, nested paths into `status`; `custom-columns` and `--sort-by` as friendlier alternatives; the exam rarely allows "just `kubectl describe`" — you must output exactly the asked field.

Créer 4 deployments avec 4 pod et image différentes et différents replicas dans le namespace test-backup :

kubectl create namespace test-backup

kubectl create deployment app1 --image=nginx:latest --replicas=2 -n test-backup
kubectl create deployment app2 --image=redis:alpine --replicas=3 -n test-backup
kubectl create deployment app3 --image=python:3.9 --replicas=4 -n test-backup
kubectl create deployment app4 --image=busybox --replicas=1 -n test-backup -- sleep 3600


En utilisant JsonPath, écrivez les commandes Kubernetes permettant d’extraire :

0: Afficher le JSON complet d’un objet Kubernetes

1:Trouver le nom du premier pod du namespace test-backup

2:Lister tous les noms de pods

---
hideInToc: true
---

#### W37: Troubleshooting applicatif

> **Concept** — Application debugging is a funnel: `describe` (events) → `logs` (app output) → `exec` (inside the container) → Service/Endpoints → ConfigMaps/Secrets. Each step eliminates a layer.

> **Challenges** — Mapping symptoms to causes fast: `ImagePullBackOff` (image/registry), `CrashLoopBackOff` (app exits — use `--previous`), `CreateContainerConfigError` (missing key), empty Service endpoints (selector or readiness), connection refused (port mismatch); fixing in the right place (manifest, not container state).

kubectl describe pod -n troubleshooting-exercise
kubectl logs -n troubleshooting-exercise -l app=myapp
`kubectl exec -it -n troubleshooting-exercise <pod-name> -- /bin/sh`
kubectl get svc -n troubleshooting-exercise
kubectl get secrets -n troubleshooting-exercise

---
hideInToc: true
---

#### W38: troubleshooting ControlPlane

> **Concept** — Control-plane components run as static pods: a broken scheduler stops pod placement, a broken controller-manager stops reconciliation, a broken apiserver stops everything. Worker failures surface as `NotReady` nodes.

> **Challenges** — Locating the failing component (`kubectl get pods -n kube-system`, `crictl ps`, `crictl logs`, `journalctl -u kubelet`) when kubectl itself may be down; fixing static pod manifests under `/etc/kubernetes/manifests` and kubelet config (`kubelet.conf`, kubelet config.yaml) on the right node; recognizing x509/certificate errors vs connection refused.

(k3s : composants dans le process unique k3s, pas de static pods apiserver/scheduler/controller-manager — diagnostics read-only disponibles sans rien casser : `kubectl get --raw='/readyz?verbose'`, `kubectl get --raw='/livez?verbose'`, `kubectl get componentstatuses`, conditions du nœud, events ; logs via `journalctl -u k3s`)

1:
 vi /etc/kubernetes/manifests/kube-scheduler.yaml

changer la command : kube-scheduler par kube_scheduler

demander à faire un run de :

kubec run nginx --image= nginx

2:

kubectl create deployment test --image nginx --replicas 2

vérifier que tout est OK

vi /etc/kubernetes/manifests/kube-controller-manager.yaml
modifier   - --kubeconfig=/etc/kubernetes/controller-manager.conf -->   - --kubeconfig=/etc/kubernetes/controller-manager.config

 kubectl scale deployment test --replicas=4

3:

vi /etc/kubernetes/manifests/kube-apiserver.yaml
 modifier le certificat     - --tls-cert-file=/etc/kubernetes/pki/apiserver.crt -->     - --tls-cert-file=/etc/kubernetes/pki/apiserver.crte

 faire un kubectl get pods

 sudo ctr -n k8s.io containers list | grep kube-apiserver

 sudo crictl logs 2273c748c2b5e09b22fcdb155398a1376236c062d3a37c423869f2bb9a81aa76

sudo journalctl -u kubelet -f

 sudo crictl ps | grep etcd

 sudo cat /var/log/pods/kube-system_kube-apiserver*/kube-apiserver/*.log | tail -n 50

 w38 troubleshooting worker nodes:

1:
 se conneter sur worker 1
 service kubelet status
 service kubelet stop

se connetcer sur master : kubectl get nodes 

 se conneter sur worker 1
 service kubelet start
 service kubelet status

 se connetcer sur master : kubectl get nodes 

 2:

 se connecter au worker1

 vi /var/lib/kubelet/config.yaml


 modifier cette ligne clientCAFile: /etc/kubernetes/pki/ca.crt  --> clientCAFile: /etc/kubernetes/pki/cabc.crt


 sudo journalctl -u kubelet --no-pager | tail -50


3:

 vi /etc/kubernetes/kubelet.conf

 modifier server: https://10.0.101.139:6443 vers server: https://10.0.101.139:6445

sudo journalctl -u kubelet --no-pager | grep -i kubelet.conf

---
hideInToc: true
---

#### W39 Kustomize

> **Concept** — Kustomize renders plain YAML into variants without templating: a `base` plus overlays (`dev`/`prod`) transformed by resources, images, commonLabels, namePrefix and patches.

> **Challenges** — Layer ordering and the base/overlay directory contract; `kubectl apply -k` vs piping `kustomize build`; strategic-merge vs JSON6902 patches; label transformers and their `includeSelectors` semantics; deleting through kustomize (`delete -k`) so overlays stay in sync. (`commonLabels` est déprécié en kustomize v5 — préférer `labels:` avec `includeSelectors: false`.)

1st exe:

kubectl create ns nskusto

kubectl config set-context --current --namespace=nskusto

base/
 ├── deployment.yaml
 ├── service.yaml
 ├── kustomization.yaml

kustomize build base/ | kubectl apply -f -

kubectl apply -k base/

supprimer les ressources :

kubectl delete -k ./   (depuis le répertoire contenant le kustomization.yaml ; sinon kubectl delete -k base/)
Ajouter une suppression spécifique avec resourcesToRemove (Kustomize v5.0+)

modifier kustomization.yaml et supprimer la partie   env: dev

kustomize build base/ | kubectl apply -f -

kubectl apply -k base/

Voir les changements 

2nd:

kustomize-example/
 ├── base/
 │   ├── deployment.yaml
 │   ├── service.yaml
 │   ├── kustomization.yaml
 ├── overlays/
 │   ├── dev/
 │   │   ├── kustomization.yaml
 │   ├── prod/
 │   │   ├── kustomization.yaml

 kustomize build overlays/dev/
 kustomize build overlays/prod/

 kubectl apply -k overlays/dev/

 kubectl apply -k overlays/prod/


kustomize build overlays/dev/ | kubectl delete -f -

---
hideInToc: true
---

#### W40: PodDisruptionBudget

> **Concept** — A PDB sets a floor of availability (`minAvailable` or `maxUnavailable`) for a set of pods, enforced on **voluntary** disruptions performed through the eviction API (drains, controllers).

> **Challenges** — `kubectl delete pod` bypasses the PDB — only eviction respects it; too strict a budget can block node drains entirely; `ALLOWED DISRUPTIONS` in `kubectl get pdb` is the verification reflex; PDB + deployment replicas must be sized coherently (a PDB cannot protect from node crashes).

---
hideInToc: true
---

#### W41: PriorityClass

> **Concept** — PriorityClasses give pods an integer priority: higher-priority pods are scheduled first and, by default, can **preempt** (evict) lower-priority pods when resources are missing. Setup first: metrics-server + `kubectl top`.

> **Challenges** — Preemption has cluster-wide side effects (random victims rescheduled); `preemptionPolicy: Never` keeps ordering without evictions; `globalDefault` marks the class applied when none is set; priority + resource requests together decide who wins contention.

************** Install metric server ***************
(k3s : metrics-server déjà embarqué et fonctionnel — `kubectl top nodes` doit marcher, section à ne suivre que sur un cluster sans metrics-server)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl edit deployment metrics-server -n kube-system

spec:
  containers:
  - name: metrics-server
    args:
      - --cert-dir=/tmp
      - --secure-port=4443                              # Avoid conflict with kubelet's 10250
      - --kubelet-insecure-tls                          # Bypass self-signed cert validation
      - --kubelet-preferred-address-types=InternalIP,ExternalIP,Hostname
      - --metric-resolution=15s
    ports:
      - name: https
        containerPort: 4443                             # Match the secure-port above
        protocol: TCP
    livenessProbe:
      httpGet:
        path: /livez
        port: 4443                                      # Must match containerPort
        scheme: HTTPS
    readinessProbe:
      httpGet:
        path: /readyz
        port: 4443                                      # Must match containerPort
        scheme: HTTPS
************** End Install metric server ***************


---
hideInToc: true
---

#### W42: HorizontalPodAutoscaler (HPA)

> **Concept** — The HPA scales a Deployment's replica count automatically from metrics (CPU utilization vs requests, or custom metrics) between `minReplicas` and `maxReplicas`.

> **Challenges** — Prerequisites: metrics-server running and CPU **requests** set on containers (otherwise utilization is undefined); `TARGETS: <unknown>` means metrics are broken; scaling behavior tuning (`stabilizationWindowSeconds`, scale up/down policies) prevents flapping; editing/patching an HPA in place instead of recreating it; exporting clean YAML (`status` must be stripped).

1:
Create a deployment webapp in delta environment with nginx image
with
resources:
  requests:
    cpu: "200m"
  limits:
    cpu: "500m"

2:
You can verify the existing state with :
kubectl get deployment webapp -n delta
kubectl top pods -n delta

3:
Using the kubectl autoscale command, create a HorizontalPodAutoscaler named webapp-hpa in the delta namespace that targets the webapp Deployment. Configure it with :

Target CPU utilization : 50%

Minimum replicas : 2

Maximum replicas : 8

***********

kubectl autoscale deployment webapp \
  --cpu-percent=50 \
  --min=2 \
  --max=8 \
  -n delta \
  --name=webapp-hpa

(--cpu-percent est déprécié : alternative `--cpu=50%` ; les deux fonctionnent)

*************


4: Verify the HPA status

Confirm the HPA has been created and is able to read metrics. The TARGETS column in kubectl get hpa must not show `<unknown>` permanently. Describe the HPA and identify the current number of desired replicas and the last scaling event message.

kubectl get hpa -n delta

Décrire l’HPA

kubectl describe hpa webapp-hpa -n delta

5: Export the equivalent YAML manifest

Without deleting the existing HPA, output the YAML manifest of the webapp-hpa object to a file located at /tmp/webapp-hpa.yaml. The file must be a valid, clean Kubernetes manifest (remove any creationTimestamp, resourceVersion, uid, and status fields).

kubectl get hpa webapp-hpa -n delta -o yaml > /tmp/webapp-hpa.yaml

6: Update the HPA policy

Edit the existing webapp-hpa HPA to change the maximum replicas from 8 to 10 and the target CPU utilization to 60%. Do not delete and re-create the HPA.

**********************
kubectl edit hpa webapp-hpa -n delta


```
kubectl patch hpa webapp-hpa -n delta \
  --type='json' \
  -p='[
    {"op":"replace","path":"/spec/maxReplicas","value":10},
    {"op":"replace","path":"/spec/metrics/0/resource/target/averageUtilization","value":60}
  ]'
```
**********************

7:Add a stabilization window (downscale behavior)
Patch webapp-hpa in namespace delta to set a downscale stabilization window of 120 seconds.

```
kubectl patch hpa webapp-hpa -n delta \
  --type='merge' \
  -p='{
    "spec": {
      "behavior": {
        "scaleDown": {
          "stabilizationWindowSeconds": 120
        }
      }
    }
  }'
```

8: Validation Criteria

# ✅ Task 1 — HPA exists
kubectl get hpa webapp-hpa -n delta
# Expected: NAME=webapp-hpa, REFERENCE=Deployment/webapp, MINPODS=2, MAXPODS=8
# (état après la Tâche 3 ; après la Tâche 6, MAXPODS passe à 10)

# ✅ Task 2 — HPA can read metrics
kubectl describe hpa webapp-hpa -n delta | grep -E "AbleToScale|ScalingActive|Conditions|Metrics"
# Expected: AbleToScale=True, ScalingActive=True

# ✅ Task 3 — YAML file is valid
cat /tmp/webapp-hpa.yaml | grep -E "kind|name|minReplicas|maxReplicas|averageUtilization"
# Expected: kind: HorizontalPodAutoscaler, name: webapp-hpa, minReplicas: 2, maxReplicas: 8

# ✅ Task 4 — Updated values
kubectl get hpa webapp-hpa -n delta \
  -o jsonpath='{.spec.maxReplicas} {.spec.metrics[0].resource.target.averageUtilization}'
# Expected: 10 60

# ✅ Task 5 — Stabilization window
kubectl get hpa webapp-hpa -n delta \
  -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}'
# Expected: 120


---
hideInToc: true
---

#### W43: VerticalPodAutoscaler (VPA)

> **Concept** — The VPA recommends (and can apply) right-sized CPU/memory **requests** per container, bounded by a `resourcePolicy` (`minAllowed`/`maxAllowed`). Install it from the autoscaler repo (`vpa-up.sh`).

> **Challenges** — Update modes: `Off` (recommendations only), `Initial` (new pods only), `Auto`/`Recreate` (the updater **evicts** pods to resize them — expect restarts); distinguishing `target` vs `uncappedTarget` (policy-clipped vs raw recommendation); running VPA and HPA on the same CPU metric is unsupported — combine carefully.

0: install VPA 

# Cloner le repo autoscaler
git clone https://github.com/kubernetes/autoscaler.git
cd autoscaler/vertical-pod-autoscaler

# Installer tout (CRDs + RBAC + composants)
./hack/vpa-up.sh

# Vérifier les 3 pods VPA
kubectl get pods -n kube-system | grep vpa

1:

Create a VerticalPodAutoscaler object named vpa-api-backend in bravo env

Uses update mode Off (recommendations only, no pod modification)

Enforces the following resource policy on the api-backend container:

minimum allowed: cpu: 100m, memory: 128Mi

maximum allowed: cpu: 500m, memory: 1Gi

2:
 Inspect VPA Recommendations

 # Afficher tout le bloc recommendation (lisible)
kubectl get vpa vpa-api-backend -n bravo -o yaml | sed -n '/status:/,$p'

# Extraire lowerBound
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].lowerBound}'

# Extraire target
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].target}'

# Extraire upperBound
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].upperBound}'

# Extraire uncappedTarget
kubectl get vpa vpa-api-backend -n bravo -o jsonpath='{.status.recommendation.containerRecommendations[0].uncappedTarget}'

3:
Switch VPA to Auto mode

Mettre à jour uniquement le updateMode en Auto (sans toucher à la resourcePolicy) :

Option A — patch (rapide) :
kubectl patch vpa vpa-api-backend -n bravo --type='merge' -p '{"spec":{"updatePolicy":{"updateMode":"Auto"}}}'

Option B — modifier le manifeste et kubectl apply -f (si vous préférez fichier) : changez updateMode: "Off" → updateMode: "Auto" puis :
kubectl apply -f vpa-api-backend-auto.yaml

4:
Verify Pod Restart and New Resource Values

After switching to Auto mode, verify that:

The pods of the api-backend Deployment have been restarted (new pod age)

The new pods are running with updated resource requests that reflect the VPA recommendation

---
hideInToc: true
---

#### W44: Gateway API

> **Concept** — The Gateway API is the successor of Ingress: role-oriented resources (GatewayClass, Gateway, HTTPRoute) with native traffic splitting, header matching and cross-namespace controls. It requires installing CRDs **and** a controller (NGINX Gateway Fabric here).

> **Challenges** — Two-layer installation (Gateway API CRDs + controller deployment) and controller wiring through `gatewayClassName`; listener rules (`protocol`, `port`, `allowedRoutes` from same-namespace/selector/all); routes attach via `parentRefs`; NodePort exposure of the controller for testing.

install NGINX Gateway Fabric as the controller.

(Traefik embarqué dans k3s ne sert pas le Gateway API par défaut : installer les CRDs Gateway API + un contrôleur compatible, ici NGINX Gateway Fabric — installation et routage vérifiés)

Install the Gateway API resources
kubectl kustomize "https://github.com/nginx/nginx-gateway-fabric/config/crd/gateway-api/standard?ref=v1.5.1" | kubectl apply -f -

Deploy the NGINX Gateway Fabric CRDs
kubectl apply -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v1.6.1/deploy/crds.yaml

Deploy NGINX Gateway Fabric
kubectl apply -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v1.6.1/deploy/nodeport/deploy.yaml

Verify the Deployment
kubectl get pods -n nginx-gateway

View the nginx-gateway service
kubectl get svc -n nginx-gateway nginx-gateway -o yaml

Update the nginx-gateway service to expose ports 30080 for HTTP and 30081 for HTTPS
```
kubectl patch svc nginx-gateway -n nginx-gateway --type='json' -p='[
  {"op": "replace", "path": "/spec/ports/0/nodePort", "value": 30080},
  {"op": "replace", "path": "/spec/ports/1/nodePort", "value": 30081}
]'
```

*****************************

Create a Kubernetes Gateway resource with the following specifications:

Name: web-gw
Namespace: engineering
Gateway Class Name: nginx
Listeners:
Protocol: HTTP
Port: 80
Name: http
Allowed Routes: All namespaces

*******************************

Create an HTTPRoute resource named app-route with these simplified requirements:

Attach it to the Gateway named web-gw.
Route all traffic whose path starts with / to the existing Service frontend-svc.
Use Service port 80.
Create the resource in the namespace engineering.

kubectl get gateway -n engineering
kubectl get httproute -n engineering
kubectl describe httproute app-route -n engineering

---
hideInToc: true
---

#### W45: Blue-Green Strategy

> **Concept** — Blue-green runs two full versions side by side and moves 100% of the traffic at once by flipping a Service selector (`version: blue` → `green`): instant cutover, instant rollback.

> **Challenges** — Doubling resource consumption during the transition; the switch is only atomic if labels/selectors are designed for it (`app` shared, `version` discriminator); validating green before deleting blue — otherwise there is nothing to roll back to; stateful apps need schema compatibility between versions.

Déploiement des deux versions

basculer vers Green

kubectl patch service nginx-service -p '{"spec":{"selector":{"app":"nginx","version":"green"}}}'


---
hideInToc: true
---

#### W46: Canary strategy

> **Concept** — A canary releases the new version to a small share of users first. With a plain Service, the share equals the pod-count proportion (4 stable + 1 canary ≈ 20% of traffic) since kube-proxy balances evenly.

> **Challenges** — Coarse granularity: 1 pod = 1/N of traffic, and the canary must handle its proportional load; promoting means scaling canary up and stable down to 0, rolling back means deleting the canary; weighted routing at ingress/Gateway level (traffic split by percentage) gives finer control independent of replica counts.

Le Service va diriger le trafic vers tous les Pods qui ont app: nginx, peu importe la version. Ici, 
la proportion de trafic dépend du nombre de Pods.

Exemple :

4 Pods nginx:1.22
1 Pod nginx:1.23

→ environ 20% du trafic va au canary.

Étapes pour basculer :

Si les tests canary sont OK ➝ augmenter les réplicas du nginx-canary et supprimer ou mettre à 0 ceux de nginx-stable.

Sinon ➝ supprimer le canary.



