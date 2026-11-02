
---
hideInToc: true
---

### Workshops

---
hideInToc: true
---

#### W1: Pods

> **Concept** — Un Pod est la plus petite unité déployable de Kubernetes : un ou plusieurs conteneurs partageant le réseau, le stockage et le cycle de vie. C'est l'objet sur lequel tout le reste se construit.

> **Challenges** — Les noms d'images doivent être exacts (ErrImagePull/ImagePullBackOff), les pods sont jetables (ne « réparez » jamais un pod en place, remplacez-le), et le débogage nécessite `describe`, `logs` et `-o wide`. Les approches impérative (`kubectl run`) et déclarative (YAML + `apply`) doivent toutes deux être maîtrisées.


---
hideInToc: true
---

#### W2: SecurityContext

> **Concept** — Un SecurityContext contrôle les paramètres de sécurité d'un pod ou d'un conteneur : UID/GID (`runAsUser`), capacités Linux, mode privilégié, permissions du système de fichiers.

> **Challenges** — Appliquer le principe de moindre privilège : les conteneurs ne doivent pas tourner en root. Les réglages au niveau du pod s'appliquent à tous les conteneurs, ceux au niveau du conteneur les surchargent (et certaines options, comme les capabilities, n'existent qu'au niveau du conteneur). Vérifier l'identité effective nécessite de lire `ps aux` / `/proc` dans le conteneur.


---
hideInToc: true
---

#### W3: multi-container pod & init pod

> **Concept** — Les pods peuvent héberger plusieurs conteneurs coopérants (motif sidecar) et des conteneurs init spéciaux qui s'exécutent séquentiellement avant le démarrage des conteneurs applicatifs — idéal pour attendre des dépendances, initialiser une configuration ou précharger des données.

> **Challenges** — Les conteneurs init doivent tous se terminer avec succès, sinon les conteneurs applicatifs ne démarrent jamais (pod bloqué en `Init:Error`/`Init:CrashLoopBackOff`). Tous les conteneurs d'un pod partagent l'IP et les ports (conflits de ports), et chaque conteneur a ses propres logs (`kubectl logs -c`).


---
hideInToc: true
---

#### W4: Pod logging

> **Concept** — Kubernetes expose les stdout/stderr des conteneurs via `kubectl logs`, et la consommation CPU/mémoire en temps réel via `kubectl top` (pods et nodes).

> **Challenges** — Les logs disparaissent avec le pod (il faut un agrégateur de logs en production) ; `--previous` récupère les logs d'une instance de conteneur plantée ; `kubectl top` échoue silencieusement sans metrics-server installé. Les logs sont le premier outil de toute session de débogage.


---
hideInToc: true
---

#### W5: ReplicaSet

> **Concept** — Un ReplicaSet maintient un nombre constant de pods identiques grâce à un sélecteur de labels : supprimez un pod et un remplaçant apparaît ; modifiez le nombre dans la spec et des pods sont ajoutés ou retirés.

> **Challenges** — Le sélecteur doit correspondre aux labels du template du pod (la création est rejetée sinon) ; le passage à l'échelle peut se faire de manière impérative (`kubectl scale`), par édition, ou en mettant à jour le YAML ; supprimer le ReplicaSet supprime tous les pods qu'il possède (modèle d'appartenance/garbage collection).


---
hideInToc: true
---

#### W6: Deployments 

> **Concept** — Un Deployment gère les ReplicaSets pour vous et ajoute des mises à jour déclaratives : rollouts, historique des révisions et rollbacks. C'est la façon standard d'exécuter des charges de travail sans état.

> **Challenges** — Comprendre la chaîne d'appartenance (Deployment → ReplicaSet → Pods) et la cascade de suppressions ; générer des manifests avec `--dry-run=client -o yaml` ; un Deployment ne fait rien sans correspondance correcte sélecteur/template. Ses capacités de rollout sont détaillées dans le W18.


---
hideInToc: true
---

#### W7: Namespaces

> **Concept** — Les Namespaces divisent un cluster unique en sous-clusters virtuels : portée des noms de ressources, politiques RBAC et quotas. `default`, `kube-system`, `kube-public` et `kube-node-lease` existent d'origine.

> **Challenges** — Oublier que kubectl est scopé par namespace (un pod « manquant » est souvent simplement dans un autre namespace) ; changer de namespace via le contexte (`kubectl config set-context --current --namespace=...`) ; supprimer un namespace supprime **tout** ce qu'il contient. Certaines ressources (nodes, PV) sont scopées au cluster et vivent hors des namespaces.


---
hideInToc: true
---

#### W8: Configmaps & Secrets

> **Concept** — Les ConfigMaps découplent la configuration des images (clés individuelles via `valueFrom` ou toute la map via `envFrom`) ; les Secrets font de même pour les données sensibles.

> **Challenges** — Choisir entre injecter une seule clé vs la map complète ; les variables d'environnement sont fixées au démarrage du conteneur (les changements nécessitent un redémarrage du pod, contrairement aux volumes montés) ; les données des Secrets ne sont que codées en base64 — pas chiffrées — et leur accès doit être restreint par RBAC ; une clé manquante produit `CreateContainerConfigError`.


---
hideInToc: true
---

#### W9: ServiceAccount

> **Concept** — Un ServiceAccount est l'identité d'une charge de travail : les pods utilisent son token pour s'authentifier auprès de l'API Kubernetes, et les règles RBAC lui accordent des permissions.

> **Challenges** — Les pods montent automatiquement le token du ServiceAccount `default` — désactivez-le (`automountServiceAccountToken: false`) quand l'application n'a pas besoin d'accéder à l'API (moindre privilège) ; accorder des permissions nécessite un Role + RoleBinding ; l'authentification n'est pas l'autorisation : un token valide sans bindings reçoit `403 Forbidden`.


---
hideInToc: true
---

#### W10: Manual Scheduling

> **Concept** — Normalement kube-scheduler place les pods sur les nodes ; définir `nodeName` directement dans la spec du pod contourne complètement le scheduler — le kubelet exécute le pod là où vous l'avez indiqué.

> **Challenges** — Aucune vérification de faisabilité n'est effectuée (ressources, taints, affinity ignorés) ; `nodeName` ne peut pas être édité sur un pod en cours d'exécution (supprimer et recréer, ou utiliser l'API bind) ; en pratique, c'est utilisé pour des placements de type statique, des pods de bootstrap et des scénarios d'examen CKA.


---
hideInToc: true
---

#### W11: Resource Requirements

> **Concept** — Les `requests` sont ce que le scheduler réserve pour placer un pod ; les `limits` sont le maximum qu'un conteneur peut consommer. Elles pilotent la planification, le calcul de capacité des nodes et les classes QoS (Guaranteed, Burstable, BestEffort).

> **Challenges** — Le CPU au-delà de la limite est bridé (throttled), mais la mémoire au-delà de la limite tue le conteneur (OOMKilled) ; un pod dont les requests ne rentrent sur aucun nœud reste Pending (`Insufficient cpu/memory`) ; les requests doivent être définies pour que le HPA fonctionne (W42) ; dimensionner les requests est un arbitrage constant entre gaspillage et pénurie.


---
hideInToc: true
---

#### W12: Taints and Tolerations

> **Concept** — Les taints repoussent les pods des nodes ; une toleration correspondante dans la spec du pod permet de le planifier sur le nœud taché. Utilisées pour dédier des nodes à des charges spéciales (GPU, control-plane).

> **Challenges** — Trois effets à maîtriser : `NoSchedule`, `PreferNoSchedule`, `NoExecute` (évince aussi les pods en cours d'exécution) ; les taints **repoussent** mais n'attirent jamais — pour forcer un pod sur un nœud, il faut quand même `nodeSelector`/`affinity` ; la toleration doit correspondre exactement en clé, valeur, opérateur et effet.


---
hideInToc: true
---

#### W13: Node Selector & Node Affinity

> **Concept** — Les labels sur les nodes plus `nodeSelector` ou les règles d'affinité de nœud orientent les pods vers les nodes correspondants. L'affinité ajoute des expressions riches (`In`, `Exists`, pondérations) et des contraintes required vs preferred.

> **Challenges** — `required...` bloque totalement la planification si aucun nœud ne correspond (le pod reste Pending) ; `preferred...` n'est qu'une indication ; `IgnoredDuringExecution` signifie que des changements de labels ultérieurs ne déplacent jamais les pods en cours d'exécution ; les taints repoussent, l'affinité attire — les vraies politiques de placement combinent souvent les deux.


---
hideInToc: true
---

#### W14: Readiness and Liveness Probes

> **Concept** — Les probes permettent à la plateforme d'observer la santé des conteneurs : la readiness contrôle si le pod reçoit du trafic (endpoints des Services), la liveness contrôle si le conteneur est redémarré.

> **Challenges** — Confondre les deux sémantiques (readiness en échec = retiré du Service, pas de redémarrage ; liveness en échec = conteneur tué et redémarré) ; des probes mal réglées provoquent des tempêtes de redémarrage ou masquent des pannes ; les types (`httpGet`, `exec`, `tcpSocket`) et les délais (`initialDelaySeconds`, `periodSeconds`, `failureThreshold`) doivent correspondre au temps de démarrage réel de l'application.


---
hideInToc: true
---

#### W15: Labels Selector Annotations

> **Concept** — Les labels sont des paires clé/valeur identifiantes qui alimentent la sélection partout (Services, ReplicaSets, filtres de deployments, network policies). Les annotations portent des métadonnées non identifiantes pour les outils et les humains.

> **Challenges** — Les contrôleurs rejettent les manifests dont le sélecteur ne correspond pas au template du pod ; modifier un label existant nécessite `--overwrite` ; les labels doivent suivre une syntaxe stricte (63 caractères, alphanumériques + `-_.`) alors que les annotations acceptent n'importe quoi ; les sélecteurs sont aussi la base du filtrage `-l` à l'examen.


---
hideInToc: true
---

#### W16: DaemonSets

> **Concept** — Un DaemonSet exécute exactement un réplica de pod par nœud (ou par sous-ensemble de nodes correspondant) — le motif pour les agents : collecteurs de logs, démons de monitoring, plugins CNI, kube-proxy lui-même.

> **Challenges** — Pas de champ `replicas` : le passage à l'échelle suit automatiquement le cycle de vie des nodes (nouveau nœud = nouveau pod) ; les pods de DaemonSet ont besoin de tolerations pour tourner sur les nodes control-plane ; les mises à jour se déploient nœud par nœud (`maxUnavailable`) et un template d'agent défectueux peut casser tous les nodes d'un coup.


---
hideInToc: true
---

#### W17: Static Pod

> **Concept** — Les static pods sont gérés directement par le kubelet à partir de fichiers de manifest dans `--pod-manifest-path` (généralement `/etc/kubernetes/manifests`), sans scheduler ni contrôleur. Tout le control plane fonctionne ainsi.

> **Challenges** — L'API server ne fait que refléter une copie en lecture seule (nom suffixé du nom du nœud) ; supprimer le pod via kubectl ne fait rien tant que le fichier existe — éditez ou retirez le fichier sur le nœud ; pas de Deployments/ReplicaSets/owner references possibles.


---
hideInToc: true
---

#### W18: Rolling updates & Rollbacks in deployment

> **Concept** — Les Deployments versionnent chaque changement en révision. `RollingUpdate` (défaut : 25% maxSurge/maxUnavailable) remplace les pods progressivement sans interruption de service ; `Recreate` tue tout d'abord ; `rollout undo` restaure n'importe quelle révision précédente.

> **Challenges** — Choisir entre disponibilité (`RollingUpdate`) et bascule propre (`Recreate`) ; observer la progression avec `rollout status`/`history` ; revenir à la révision précédente ou à une révision spécifique (`--to-revision`) ; une mauvaise image signifie des pods bloqués (`ImagePullBackOff`) qui stoppent le rollout — connaître `kubectl rollout pause/resume`.


---
hideInToc: true
---

#### W19: Cluster upgrade

> **Concept** — Les mises à niveau de cluster suivent une séquence stricte : sauvegarde, drain, mise à niveau de `kubeadm` sur le control plane, `kubeadm upgrade apply`, puis kubelet/kubectl par nœud, uncordon, et répétition pour les workers.

> **Challenges** — Une version minor à la fois, pas de saut ; le décalage de versions entre kubelet et control plane doit rester dans les limites supportées ; `kubectl drain` respecte les PDB ; une sauvegarde etcd avant la mise à niveau est la seule vraie sécurité ; les manifests de static pods sont régénérés par kubeadm — les éditions manuelles sont perdues.


---
hideInToc: true
---

#### W20: How to issue a certificate for a user

> **Concept** — L'API CSR (`certificates.k8s.io/v1`) permet de demander des certificats X.509 via le cluster : générer une clé + CSR avec openssl, soumettre un CertificateSigningRequest, l'approuver, et la CA du cluster le signe.

> **Challenges** — Le `spec.request` encodé en base64 et le `signerName`/`usages: client auth` corrects doivent être justes, sinon la CSR est rejetée ; l'approbation (`certificatesigningrequests/approval` protégée par RBAC) précède l'émission par le kube-controller-manager ; le certificat émis devient ensuite une credential utilisateur kubeconfig (→ W21).


---
hideInToc: true
---

#### W21: kubeConfig

> **Concept** — Les fichiers kubeconfig contiennent trois sections — clusters, users, contexts — et `kubectl` choisit un contexte (cluster + utilisateur + namespace). Les utilisateurs peuvent s'authentifier avec des certificats, des tokens ou des plugins exec.

> **Challenges** — Plusieurs clusters/identités doivent coexister (`KUBECONFIG` peut fusionner plusieurs fichiers) ; `kubectl config set-cluster/set-credentials/set-context` construisent le fichier étape par étape ; un certificat valide ne fait qu'authentifier — sans bindings RBAC, chaque appel renvoie `403 Forbidden`.


---
hideInToc: true
---

#### W22: NetworkPolicies

> **Concept** — Les NetworkPolicies filtrent le trafic des pods en L3/L4 (sélecteurs sur pods, namespaces, IPs ; règles ingress/egress). Sélectionner un pod bascule cette direction en **refus par défaut**.

> **Challenges** — L'application dépend d'un CNI qui supporte les policies (Calico, Cilium…) — sinon les règles existent mais ne font rien ; les règles egress doivent explicitement autoriser le DNS, sinon la résolution de noms casse ; les sélecteurs de namespace et de pod se combinent dans la liste `from` (sémantique OU) ; les tests nécessitent des pods agissant comme clients (`kubectl exec` + wget/curl).


---
hideInToc: true
---

#### W23: Jobs

> **Concept** — Un Job exécute des pods jusqu'à **achèvement** (pas indéfiniment) : traitements par lots, migrations, scripts ponctuels. `completions` compte les pods réussis, `parallelism` borne la concurrence.

> **Challenges** — `restartPolicy` doit être `OnFailure` ou `Never` (jamais `Always`) ; les charges instables ont besoin de `backoffLimit` ou le Job meurt avec `BackoffLimitExceeded` ; les pods terminés s'accumulent et devraient utiliser `ttlSecondsAfterFinished` ; distinguer les échecs de Job des échecs de pod dans les logs est un piège classique d'examen.


---
hideInToc: true
---

#### W24: CronJobs

> **Concept** — Un CronJob crée des Jobs selon un planning cron (`* * * * *` = chaque minute). Il enveloppe la sémantique de Job du W23 avec un déclenchement temporel.

> **Challenges** — Les plannings manqués pendant l'arrêt du contrôleur (`startingDeadlineSeconds`, >100 manqués = alerte + arrêt) ; `concurrencyPolicy` (Allow/Forbid/Replace) décide ce qui se passe quand les exécutions se chevauchent ; les plannings sont dans le fuseau horaire du contrôleur ; suspendre/reprendre via `spec.suspend`.


---
hideInToc: true
---

#### W25: Services

> **Concept** — Un Service fournit une IP virtuelle stable + un nom DNS devant un ensemble changeant de pods, sélectionnés par labels ; kube-proxy programme les règles d'équilibrage de charge. Types : ClusterIP (défaut), NodePort, LoadBalancer.

> **Challenges** — Les Endpoints n'incluent que les pods **Ready** correspondant au sélecteur (les readiness probes comptent !) ; un décalage `port` (Service) vs `targetPort` (conteneur) = connection refused ; les noms DNS suivent `<svc>.<namespace>.svc.cluster.local` ; tester depuis l'intérieur du cluster nécessite un pod d'aide (curl/busybox).


---
hideInToc: true
---

#### W26: Ingress

> **Concept** — Un Ingress est un routeur L7 : règles de routage HTTP(S) par hôte et chemin vers des Services backend, avec terminaison TLS. Il nécessite un contrôleur Ingress (NGINX, Traefik…) pour faire quoi que ce soit.

> **Challenges** — Pas de contrôleur = pas d'ADDRESS et pas de trafic ; sémantique de `pathType` (Prefix/Exact/ImplementationSpecific) ; `ingressClassName` sélectionne le contrôleur ; les tests s'appuient sur des headers d'hôte ou un DNS pointant vers le contrôleur ; les Services NodePort/LoadBalancer restent les alternatives L4.


---
hideInToc: true
---

#### W27: NetworkPolicies

> **Concept** — Les recettes de NetworkPolicy sont des motifs réutilisables : deny-all, allow-from-labeled-pods, allow-from-namespace, etc. La recette 02 limite le trafic vers une application en n'autorisant comme sources ingress que les pods avec un label donné.

> **Challenges** — Composer correctement les sélecteurs : `podSelector` + `namespaceSelector` dans la même entrée `from` signifie **ET**, des entrées séparées signifient **OU** ; les policies egress doivent laisser passer le DNS (UDP/TCP 53 vers kube-dns) ; les policies sont additives — sélectionner un pod du tout le bascule en refus par défaut.


---
hideInToc: true
---

#### W28: Volumes

> **Concept** — Les volumes de pod fournissent un stockage partagé par les conteneurs : `emptyDir` (éphémère, vit avec le pod) et `hostPath` (un répertoire du système de fichiers du nœud) sont les deux briques manuelles avant le stockage basé PVC.

> **Challenges** — Sémantique de durée de vie : `emptyDir` survit aux redémarrages de conteneur mais meurt avec le pod ; les données `hostPath` restent sur le nœud — un pod replanifié les perd, et `type:` (`DirectoryOrCreate`…) protège des chemins manquants ; hostPath est aussi un risque de sécurité (expose les fichiers de l'hôte) et gêne la planification.


---
hideInToc: true
---

#### W29: PersistentVolumes

> **Concept** — Un PV (ressource de cluster) et un PVC (requête de namespace) découplent la consommation de stockage du provisionnement : un PVC se lie à un PV avec des modes d'accès et une capacité compatibles, puis les pods montent la revendication.

> **Challenges** — La liaison échoue silencieusement (PVC Pending) en cas de non-correspondance de mode d'accès ou de capacité — `ReadWriteOnce`/`ReadOnlyMany`/`ReadWriteMany` doivent correspondre ; la politique de réclamation (`Retain`/`Delete`/`Recycle` déprécié) décide du sort des données après libération ; les modes d'accès sont au niveau du nœud, pas du pod.


---
hideInToc: true
---

#### W30: StorageClass

> **Concept** — Une StorageClass nomme un provisioner et des paramètres pour que les PVC soient **provisionnés dynamiquement** : réclamez la classe, et le volume est créé à la demande — plus de PV faits à la main.

> **Challenges** — Un PVC ne se lie automatiquement que si la classe existe (ou est le défaut du cluster) ; `volumeBindingMode: WaitForFirstConsumer` retarde le provisionnement jusqu'à ce qu'un pod soit planifié (bonne zone/nœud), vs `Immediate` ; `allowVolumeExpansion` et `reclaimPolicy` sont des réglages de classe qui façonnent tout le cycle de vie du stockage.


---
hideInToc: true
---

#### W31: StatefulSet

> **Concept** — Un StatefulSet donne à chaque réplica une identité stable : noms de pods prévisibles (`mongodb-0…N`), noms DNS stables via un Service headless, déploiement/passage à l'échelle ordonnés, et un PVC dédié par réplica via `volumeClaimTemplates`.

> **Challenges** — Nécessite un Service headless (`clusterIP: None`) pour l'identité ; les opérations sont séquentielles et plus lentes (un pod à la fois par défaut) ; chaque réplica garde son propre volume — la réduction ne supprime pas les PVC ; à utiliser seulement quand identité/ordre/état comptent, sinon préférer un Deployment.


---
hideInToc: true
---

#### W32: KubeConfig

> **Concept** — Un rappel du W21 : tout ce que connaît kubectl — clusters, utilisateurs, contextes — vit dans le(s) fichier(s) kubeconfig. Maîtriser sa structure est un prérequis pour les flux multi-clusters et multi-utilisateurs.

> **Challenges** — Édition manuelle vs commandes `kubectl config` ; fichiers KUBECONFIG fusionnés et précédence ; une erreur de changement de contexte pointe silencieusement kubectl vers le mauvais cluster — `kubectl config current-context` devrait être un réflexe.


---
hideInToc: true
---

#### W33: RBAC

> **Concept** — RBAC accorde des verbes sur des ressources : un Role (namespacé) ou ClusterRole définit des règles, RoleBinding/ClusterRoleBinding les attachent à des utilisateurs, groupes ou ServiceAccounts.

> **Challenges** — `apiGroups` + `resources` + `verbs` doivent être exacts (`get` ≠ `list` ≠ `watch`) ; portées : Role vs ClusterRole, et le cas subtil d'un RoleBinding référençant un ClusterRole (le restreint à un namespace) ; `kubectl auth can-i --as <user>` est l'outil de vérification et d'usurpation d'identité.


---
hideInToc: true
---

#### W34: CluserRole

> **Concept** — Les ClusterRoles étendent RBAC à tout le cluster : permissions sur tous les namespaces et accès aux ressources de niveau cluster (nodes, PV, CRD). Référencés par un RoleBinding, ils sont réutilisés comme permissions namespacées.

> **Challenges** — Choisir le type de binding à dessein : ClusterRoleBinding = partout, RoleBinding = uniquement ce namespace ; construire des permissions multi-verbes et multi-namespaces (`list` partout + `create/update/delete` dans `production`) ; auditer avec `kubectl auth can-i` par namespace.

---
hideInToc: true
---

#### W28bis: AdmissionControllers

> **Concept** — Les admission controllers sont des plugins de l'API server qui interceptent les requêtes après authentification/autorisation et avant persistance : validants ou mutateurs (NamespaceLifecycle, ResourceQuota, PodSecurity…).

> **Challenges** — Ils sont configurés dans les flags du kube-apiserver (`--enable-admission-plugins`, `--disable-admission-plugins`) — modifier ces arguments signifie toucher le control plane et le redémarrer ; un flag mal configuré peut faire planter l'API server (savoir revenir en arrière via le manifest du static pod) ; certains plugins sont toujours actifs par défaut dans les versions récentes.

---
hideInToc: true
---

#### W35: Etcd Backup

> **Concept** — etcd contient tout l'état du cluster ; un snapshot (`etcdctl snapshot save`) avec les bons certificats est la sauvegarde du cluster, et `snapshot restore` reconstruit un répertoire de données à partir de celui-ci.

> **Challenges** — etcdctl a besoin des certificats CA/serveur et du bon endpoint ; la restauration écrit un **nouveau** répertoire de données et nécessite d'arrêter le control plane et de repointer `--data-dir` dans le manifest etcd — l'API server est à l'arrêt pendant l'opération ; sans snapshot récent, les objets supprimés sont irrécupérables.

---
hideInToc: true
---

#### W36: JsonPath

> **Concept** — Les templates JSONPath (`-o jsonpath='{...}'`) extraient n'importe quel champ des objets API — le scalpel de l'examen CKA : noms de pods, versions de nodes, images de conteneurs, statuts.

> **Challenges** — Pièges de syntaxe : `items[*]` vs `items[0]`, boucles `range…end` avec séparateurs `{"\n"}`, chemins imbriqués dans `status` ; `custom-columns` et `--sort-by` comme alternatives plus simples ; l'examen permet rarement « juste `kubectl describe` » — vous devez sortir exactement le champ demandé.

---
hideInToc: true
---

#### W37: Troubleshooting applicatif

> **Concept** — Le débogage applicatif est un entonnoir : `describe` (events) → `logs` (sortie applicative) → `exec` (dans le conteneur) → Service/Endpoints → ConfigMaps/Secrets. Chaque étape élimine une couche.

> **Challenges** — Relier rapidement symptômes et causes : `ImagePullBackOff` (image/registre), `CrashLoopBackOff` (l'app quitte — utilisez `--previous`), `CreateContainerConfigError` (clé manquante), endpoints de Service vides (sélecteur ou readiness), connection refused (port incorrect) ; corriger au bon endroit (manifest, pas état du conteneur).

---
hideInToc: true
---

#### W38: Troubleshooting ControlPlane

> **Concept** — Les composants du control plane tournent en static pods : un scheduler cassé arrête le placement des pods, un controller-manager cassé arrête la réconciliation, un apiserver cassé arrête tout. Les pannes de workers se manifestent par des nodes `NotReady`.

> **Challenges** — Localiser le composant défaillant (`kubectl get pods -n kube-system`, `crictl ps`, `crictl logs`, `journalctl -u kubelet`) quand kubectl lui-même peut être en panne ; corriger les manifests de static pods sous `/etc/kubernetes/manifests` et la config kubelet (`kubelet.conf`, kubelet config.yaml) sur le bon nœud ; reconnaître les erreurs x509/certificat vs connection refused.


### W38: Troubleshooting worker nodes


---
hideInToc: true
---

#### W39 Kustomize

> **Concept** — Kustomize transforme du YAML simple en variantes sans templating : une `base` plus des overlays (`dev`/`prod`) transformés par resources, images, commonLabels, namePrefix et patches.

> **Challenges** — L'ordre des couches et le contrat de répertoires base/overlay ; `kubectl apply -k` vs le pipe de `kustomize build` ; patches strategic-merge vs JSON6902 ; transformers de labels et leur sémantique `includeSelectors` ; supprimer via kustomize (`delete -k`) pour que les overlays restent synchronisés. (`commonLabels` est déprécié en kustomize v5 — préférer `labels:` avec `includeSelectors: false`.)


---
hideInToc: true
---

#### W40: PodDisruptionBudget

> **Concept** — Un PDB fixe un plancher de disponibilité (`minAvailable` ou `maxUnavailable`) pour un ensemble de pods, appliqué aux perturbations **volontaires** effectuées via l'API d'éviction (drains, contrôleurs).

> **Challenges** — `kubectl delete pod` contourne le PDB — seule l'éviction le respecte ; un budget trop strict peut bloquer totalement les drains de nodes ; `ALLOWED DISRUPTIONS` dans `kubectl get pdb` est le réflexe de vérification ; PDB + réplicas du deployment doivent être dimensionnés de façon cohérente (un PDB ne protège pas des crashes de nodes).

---
hideInToc: true
---

#### W41: PriorityClass

> **Concept** — Les PriorityClasses donnent aux pods une priorité entière : les pods de priorité supérieure sont planifiés en premier et, par défaut, peuvent **préempter** (évincer) les pods de priorité inférieure quand les ressources manquent. D'abord l'installation : metrics-server + `kubectl top`.

> **Challenges** — La préemption a des effets de bord à l'échelle du cluster (victimes aléatoires replanifiées) ; `preemptionPolicy: Never` garde l'ordre sans évictions ; `globalDefault` marque la classe appliquée quand aucune n'est définie ; priorité + resource requests décident ensemble qui gagne la contention.


---
hideInToc: true
---

#### W42: HorizontalPodAutoscaler (HPA)

> **Concept** — Le HPA ajuste automatiquement le nombre de réplicas d'un Deployment à partir de métriques (utilisation CPU vs requests, ou métriques personnalisées) entre `minReplicas` et `maxReplicas`.

> **Challenges** — Prérequis : metrics-server en marche et **requests** CPU définies sur les conteneurs (sinon l'utilisation est indéfinie) ; `TARGETS: <unknown>` signifie que les métriques sont cassées ; le réglage du comportement de mise à l'échelle (`stabilizationWindowSeconds`, politiques scale up/down) évite l'oscillation ; éditer/patcher un HPA en place plutôt que le recréer ; exporter un YAML propre (le champ `status` doit être retiré).


---
hideInToc: true
---

#### W43: VerticalPodAutoscaler (VPA)

> **Concept** — Le VPA recommande (et peut appliquer) des **requests** CPU/mémoire dimensionnées au juste niveau par conteneur, bornées par une `resourcePolicy` (`minAllowed`/`maxAllowed`). Installez-le depuis le repo autoscaler (`vpa-up.sh`).

> **Challenges** — Modes de mise à jour : `Off` (recommandations seulement), `Initial` (nouveaux pods seulement), `Auto`/`Recreate` (l'updater **évince** les pods pour les redimensionner — attendez-vous à des redémarrages) ; distinguer `target` vs `uncappedTarget` (borné par la policy vs recommandation brute) ; faire tourner VPA et HPA sur la même métrique CPU n'est pas supporté — combinez avec précaution.

---
hideInToc: true
---

#### W44: Gateway API

> **Concept** — La Gateway API est le successeur d'Ingress : ressources orientées rôles (GatewayClass, Gateway, HTTPRoute) avec découpage de trafic natif, correspondance de headers et contrôles inter-namespaces. Elle nécessite d'installer les CRD **et** un contrôleur (NGINX Gateway Fabric ici).

> **Challenges** — Installation en deux couches (CRD Gateway API + déploiement du contrôleur) et branchement du contrôleur via `gatewayClassName` ; règles de listeners (`protocol`, `port`, `allowedRoutes` depuis same-namespace/selector/all) ; les routes s'attachent via `parentRefs` ; exposition NodePort du contrôleur pour les tests.

---
hideInToc: true
---

#### W45: Blue-Green Strategy

> **Concept** — Le blue-green fait tourner deux versions complètes côte à côte et bascule 100% du trafic d'un coup en inversant un sélecteur de Service (`version: blue` → `green`) : bascule instantanée, rollback instantané.

> **Challenges** — Doubler la consommation de ressources pendant la transition ; la bascule n'est atomique que si les labels/sélecteurs sont conçus pour cela (`app` partagé, `version` discriminateur) ; valider le green avant de supprimer le blue — sinon il n'y a rien vers quoi revenir ; les applications avec état ont besoin de compatibilité de schéma entre versions.

---
hideInToc: true
---

#### W46: Canary strategy

> **Concept** — Un canary expose d'abord la nouvelle version à une petite part des utilisateurs. Avec un Service simple, la part égale la proportion du nombre de pods (4 stable + 1 canary ≈ 20% du trafic) puisque kube-proxy équilibre uniformément.

> **Challenges** — Granularité grossière : 1 pod = 1/N du trafic, et le canary doit supporter sa charge proportionnelle ; promouvoir signifie augmenter les réplicas du canary et réduire le stable à 0, revenir en arrière signifie supprimer le canary ; le routage pondéré au niveau ingress/Gateway (répartition du trafic en pourcentage) donne un contrôle plus fin indépendant du nombre de réplicas.
