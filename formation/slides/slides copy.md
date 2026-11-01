# CKA

## Setup requirements

```
sudo snap install core

sudo snap install microk8s --classic --channel=1.28

sudo usermod -a -G microk8s ubuntu
sudo chown -f -R ubuntu ~/.kube

microk8s status --wait-ready

microk8s kubectl get nodes

alias kubectl='microk8s kubectl'
source <(microk8s.kubectl completion bash)

microk8s enable dns
microk8s enable hostpath-storage
microk8s enable ingress
microk8s enable rbac
microk8s enable dashboard


mkdir verification_script
cd verification_script

vim gpod.sh
chmod +x gpod.sh
./gpod.sh


sudo apt-get update -y
sudo apt-get install -y figlet
```

## Workshops

### W1: Pods

* Create Pod with image busybox
* Delete pod 
* Force delete pod
* Create pod oregan with image lighttpdWRONG FILE CREATION ==> kubectl apply -f file.yaml
* Change image from lighttpdWRONG to lighttpd
  * How many pods do we have now ? ==> kubectl get pods
  * Which nodes are the pods on ? ==> kubectl get pods -o wide

### W2: SecurityContext

Créer un pod hello qui execute une commande " tail -f /dev/null " avec le user 1010

comment decouvrir quel user à executer quel process ? ==> kubectl exec -it hello -- ps aux

ajouter le runAsUser au niveau du container 

quelle user est en train de faire touner le process ?

ajouter capabilities "SYS_TIME"

### W3: multi-container pod & init pod

Créer un pod multi-container avec un init pod .

Nom du pod : W3Test

Init pod :

Nom du Conteneur : init-myservice
image : busybox
command : sleep 2

Nom du Conteneur 1 : cerise
Image du Conteneur 1 : ubuntu

Nom du Conteneur 2 : rubis
Image du Conteneur 2 : postgres

### W4: Pod logging

kubectl logs -f log-generator

kubectl top pod
kubectl top nodes


### W5: ReplicaSet

créer un replicaset avec 3 replicas avec un image nginx
scale replicaset up to 5 using "kubectl scale replicaset"
scale replicaset down to 2 using "kubectl edit replicaset"
delete one pod
how many pod exists ?
delete replicaset 
how many pod exists ?


### W6: Deployments 

Créer un deployment avec 2 méthode "fichier" et "commande".
nom du deployment : myfirstdeployment
image busybox
replicas 3

how many pods ? why ?
delete pod ==> what happen ?
delete deployement 


kubectl create deployment myfirstdeployment --image=busybox --replicas=3 --dry-run=client -o yaml > my-first-deployment.yaml


### W7: Namespaces

Créer un namespace: kubectl create namespace <name>
Changer de namespace: kubectl config set-context --current --namespace=<name>
Lister les namespaces: kubectl get namespaces
Supprimer un namespace: kubectl delete namespaces <name>

### W8: Configmaps & Secrets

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

### W9: ServiceAccount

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

### W10: Manual Scheduling

1/ planfier un pod sur le noeud worker1
nom du pod : manual pod
image : nginx
nom du noeud : worker1

### W11: Resource Requirements

1/Configurez les demandes de ressources dans un pod :

Pour le CPU, configurez une demande de 100m (100 CPU).
Pour la mémoire, configurez une demande de 256Mi (256 MiB).


### W12: Taints and Tolerations

1/appliquer une taint à ce nœud en utilisant les lignes de commande

kubectl taint nodes node1 key=value:NoSchedule

kubectl describe node 

kubectl get pods -o wide

2/Scheduler le pod dans ce node 

kubectl describe pod mytoleratedpod -o wide

### W13: Node Selector & Node Affinity

Node Selector

1/Labellisation des Nœuds

kubectl label nodes <node-name> disktype=ssd

2/Configuration du Pod

Dans le fichier de configuration du pod, spécifiez le label à sélectionner.

Le pod ‘mypod’ sera programmé pour s’exécuter uniquement sur les nœuds avec le label disktype=ssd.


Node Affinity:

1/créer un pod avec une regle d’affiinité de noeud 

2/Créer un pod avec une d’affinité exist !!!

kubectl label nodes <node-name> environment


### W14: Readiness and Liveness Probes

1/Configurer un readiness probe pour un pod avec :
image : k8s.gcr.io/busybox
name: readiness-demo-container

kubectl describe pod readiness-demo

2/Déployez un Pod dans un cluster Kubernetes qui exécute un conteneur basé sur l’image nginx. 
Configurez une sonde de vivacité pour redémarrer le conteneur si le serveur Nginx ne répond pas sur le port 80.

### W15: Labels Selector Annotations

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

### W16: DaemonSets

Déployer un agent de surveillance qui Ecrit le nom du nœud sur lequel il est déployé toutes les 5 secondes.
Image Busybox

Après le déploiement, vérifiez que le DaemonSet a bien été déployé sur chaque nœud en utilisant "kubectl get pods -o wide".

### W17: Static Pod

Créer un static pod nginx sur node Worker2
vérifier cela. 


### W18: Rolling updates & Rollbacks in deployment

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
kubectl set image deployment/webapp webapp=nginx:1.21

5/Vérifier le statut du déploiement
kubectl rollout status deployment/webapp

6/Voir l’historique des révisions du déploiement
kubectl rollout history deployment/webapp

7/Rollback 
kubectl rollout undo deployment/webapp

8/Vérifier à nouveau le statut et l’historique du déploiement.
kubectl rollout status deployment/webapp
kubectl rollout history deployment/webapp

### W19: Cluster upgrade

### W20: How to issue a certificate for a user

https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/#normal-user

### W21: kubeConfig

une fois qu'on a créer un user à l'exercice précedent 
créer un cluster devops-cluster
créer un context avec le cluster devops-cluster
affecter le user à ce cluster à travers le context

faire kubectl get nodes 
kubectl get pods 

### W22: NetworkPolicies

Step 1 :

Créer une application test à partir d'un deployment image nginx
créer une application client nginx
créer un service test pour exposer le pod test
créer une networkPolicies pour DENY all traffic to an application TEST

Exécutez un shell dans le pod "client" : kubectl exec -it client -- sh.
Tentez de contacter le pod "serveur" via le Service : wget -O- serveur-service.

Step 2 :

Créer une application apiserver à partir d'un pod image nginx --labels="app=bookstore,role=api"
limiter l'accès au apiserver uniquement aux pods qui ont le label app=bookstore
tester ça en créant un nouveau pod. 

Step 3 :

Créer une application nemmé web à partir d'une image nginx et exposer là

kubectl run web --namespace=default --image=nginx --labels="app=web" --expose --port=80

Crée un nouveau namespace dragon 

créer un pod dragon dans ce namespace et accéder au pod web 
(kubectl exec -it dragon --namespace=dragon -- curl http://web.default.svc.cluster.local:80)

limiter l'accés au pod web au pod existant dans le namespace default 

### W23: Jobs

Créer un job random-failure-job
image busybox
command "exit $(($RANDOM % 2))"

completions: 3
parallelism: 3

restartPolicy: OnFailure

### W24: CronJobs

schedule run every minute

Créer un Cronjob random-failure-job
image busybox
command "'sh', '-c', 'echo Hello Kubernetes! && sleep 30'"

completions: 3
parallelism: 3

restartPolicy: OnFailure

### W25: Services

1/Créer un pod nginx
2/Créer un service pour accéder au pod nginx

avec 2 methodes : 
avec les lignes des commandes et avec les fichiers yaml

3/Tester avec Curl

curl <adresse_ip_service>

4/Tester avec curlPod

kubectl exec -it curlpod -- /bin/sh
curl http://<service_ip>

### W26: Ingress

# In tp6_resources/ folder
export USER=$(whoami)
# Replace n every YAML file
sed -i -re 's|\$\{USER\}|'${USER}'|g' *.yaml

kubectl create namespace test-${USER} -o yaml

kubectl config set-context --current --namespace training-${USER}

kubectl create deployment test-${USER} --image=nginx

kubectl describe pod
curl http://<ip>

Avec la commande kubectl expose, créez votre premier service

kubectl expose deployment training-${USER}-deploy --port=80 --target-port=8080

Cherchez l’IP de ce service kubectl get service ou kubectl describe service puis effectuez un curl sur cette IP

kubectl describe service
curl http://<ip>

### W27: NetworkPolicies

https://github.com/ahmetb/kubernetes-network-policy-recipes/blob/master/02-limit-traffic-to-an-application.md

### W28: Volumes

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

### W29: PersistentVolumes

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


quel est l’etat du pv ? et du pvc? pourquoi ? ==> politique accès différent

3/Mettre à jour le mode d’accès de la revendication pour la lier au Volume Persistant (PV).

Supprimer et recréer le PVC.

4/Mettre à jour pod-logger du w28 pour remplacer hostPath par le PVC claim-data

c’est quoi Reclaim Policy?

La "Reclaim Policy" (politique de réclamation) définie sur un volume persistant (PV) 
dans Kubernetes détermine ce qui arrive aux données et au volume lui-même après qu'il a
été libéré d'une revendication persistante de volume (PVC). Les options incluent "Retain" (conserver), qui garde le PV et les données, 
"Delete" (supprimer), qui supprime le PV et les données, et "Recycle", qui est déprécié.

### W30: StorageClass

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

### W31: StatefulSet

Créez un fichier YAML "mongodb-statefulset.yaml"
Créez un fichier mongodb-service.yaml pour définir le service

### W32: KubeConfig

pas d’exercice

### W33: RBAC

Créer un rôle qui permet de lister les pods dans un namespace spécifique.
Lister les rôles disponibles dans ce namespace.
Supprimer le rôle que vous avez créé.
Vérifier si un utilisateur spécifique peut lister des jobs dans un namespace donné.

kubectl auth can-i list jobs --as admin-user --namespace prod


### W34: CluserRole

Vous êtes un administrateur Kubernetes et on vous a demandé de créer un ClusterRole qui permettrait à certains utilisateurs de lister les pods dans tous les namespaces, 
et de créer, mettre à jour et supprimer des pods dans un namespace spécifique nommé "production".

Étape 1: Créez un ClusterRole avec les permissions nécessaires.
Étape 2: Créez un ClusterRoleBinding pour attribuer ce rôle à un utilisateur spécifique.

### W28bis: AdmissionControllers

/etc/kubernetes/manifests/kube-apiserver.yaml

vi /var/snap/microk8s/6085/args/kube-apiserver


ps aux | grep kube-apiserver

Étape 1: Activer l'Admission Controller NamespaceLifecycle

Ouvrez le fichier de configuration de l'API server. Le chemin pourrait ressembler à ceci :
/var/snap/microk8s/current/args/kube-apiserver


Ajoutez la ligne suivante pour activer l'Admission Controller NamespaceLifecycle :
--enable-admission-plugins=NamespaceLifecycle


Redémarrez MicroK8s pour appliquer les changements :
microk8s stop && microk8s start


Étape 2: Tester l'Admission Controller NamespaceLifecycle

Créez un nouveau namespace :
microk8s kubectl create namespace test-namespace


Essayez de créer une nouvelle ressource dans ce namespace pendant qu'il est en cours de suppression :

microk8s kubectl delete namespace test-namespace --now
microk8s kubectl run nginx --image=nginx -n test-namespace

Observez l'erreur indiquant que vous ne pouvez pas créer une ressource dans un namespace en cours de suppression.

Étape 3: Désactiver l'Admission Controller NamespaceLifecycle

Retournez au fichier de configuration de l'API server et retirez la ligne ajoutée précédemment.
Redémarrez MicroK8s pour appliquer les changements :

microk8s stop && microk8s start


Étape 4: Réexécuter le test

Essayez de répéter l'étape 2 sans l'Admission Controller NamespaceLifecycle et observez les différences

Vous devriez avoir observé que l'Admission Controller NamespaceLifecycle empêche la création de nouvelles ressources dans des namespaces en cours de suppression.
En désactivant l'Admission Controller, vous avez pu voir comment le comportement a changé, permettant de créer des ressources même dans des namespaces en cours de suppression.

### W35: Etcd Backup

Créer 4 deployments avec 4 pod et image différentes et différents replicas dans le namespace test-backup :

kubectl create namespace test-backup

kubectl create deployment app1 --image=nginx:latest --replicas=2 -n test-backup
kubectl create deployment app2 --image=redis:alpine --replicas=3 -n test-backup
kubectl create deployment app3 --image=python:3.9 --replicas=4 -n test-backup
kubectl create deployment app4 --image=busybox --replicas=1 -n test-backup -- sleep 3600

Faire le backup dans un dossier créer à la racine qui s'appelle snapshots 

Effacer tout les deployments dans le namespace test-backup

faire un back à paritr de celui qui existe dans le dossier snapshots

### W36: JsonPath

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

### W37: Troubleshooting applicatif

kubectl describe pod -n troubleshooting-exercise
kubectl logs -n troubleshooting-exercise -l app=myapp
kubectl exec -it -n troubleshooting-exercise <pod-name> -- /bin/sh
kubectl get svc -n troubleshooting-exercise
kubectl get secrets -n troubleshooting-exercise

### W38: troubleshooting ControlPlane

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

### W39 Kustomize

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

kubectl delete -k ./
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

### W40: PodDisruptionBudget

### W41: PriorityClass

************** Install metric server ***************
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


### W42: HorizontalPodAutoscaler (HPA)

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

*************


4: Verify the HPA status

Confirm the HPA has been created and is able to read metrics. The TARGETS column in kubectl get hpa must not show <unknown> permanently. Describe the HPA and identify the current number of desired replicas and the last scaling event message.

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


kubectl patch hpa webapp-hpa -n delta \
  --type='json' \
  -p='[
    {"op":"replace","path":"/spec/maxReplicas","value":10},
    {"op":"replace","path":"/spec/metrics/0/resource/target/averageUtilization","value":60}
  ]'
**********************

7:Add a stabilization window (downscale behavior)
Patch webapp-hpa in namespace delta to set a downscale stabilization window of 120 seconds.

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

8: Validation Criteria

# ✅ Task 1 — HPA exists
kubectl get hpa webapp-hpa -n delta
# Expected: NAME=webapp-hpa, REFERENCE=Deployment/webapp, MINPODS=2, MAXPODS=8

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


### W43: VerticalPodAutoscaler (HPA)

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
kubectl patch vpa vpa-api-backend -n production --type='merge' -p '{"spec":{"updatePolicy":{"updateMode":"Auto"}}}'

Option B — modifier le manifeste et kubectl apply -f (si vous préférez fichier) : changez updateMode: "Off" → updateMode: "Auto" puis :
kubectl apply -f vpa-api-backend-auto.yaml

4:
Verify Pod Restart and New Resource Values

After switching to Auto mode, verify that:

The pods of the api-backend Deployment have been restarted (new pod age)

The new pods are running with updated resource requests that reflect the VPA recommendation

### W44: Gateway API

install NGINX Gateway Fabric as the controller.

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
kubectl patch svc nginx-gateway -n nginx-gateway --type='json' -p='[
  {"op": "replace", "path": "/spec/ports/0/nodePort", "value": 30080},
  {"op": "replace", "path": "/spec/ports/1/nodePort", "value": 30081}
]'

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

### W45: Blue-Green Strategy

Déploiement des deux versions

basculer vers Green

kubectl patch service nginx-service -p '{"spec":{"selector":{"app":"nginx","version":"green"}}}'


### W46: Canary strategy

Le Service va diriger le trafic vers tous les Pods qui ont app: nginx, peu importe la version. Ici, 
la proportion de trafic dépend du nombre de Pods.

Exemple :

4 Pods nginx:1.22
1 Pod nginx:1.23

→ environ 20% du trafic va au canary.

Étapes pour basculer :

Si les tests canary sont OK ➝ augmenter les réplicas du nginx-canary et supprimer ou mettre à 0 ceux de nginx-stable.

Sinon ➝ supprimer le canary.



