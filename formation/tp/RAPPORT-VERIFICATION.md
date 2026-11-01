# Rapport de vérification des TP — cluster k3s local

**Environnement** : cluster k3s v1.36.5+k3s1, nœud unique `pc-seb` (control-plane), containerd 2.3.4, WSL2 Ubuntu. Traefik, metrics-server et local-path provisioner embarqués.
**Méthode** : chaque tâche de chaque `exercises.md` a été exécutée réellement sur le cluster, puis chaque `solutions.md` a été appliqué et confronté au résultat annoncé. Les TP sont exécutés dans des namespaces dédiés (adaptation mineure des noms de namespace/nœud notée au cas par cas).
**Date** : 2026-11-01

**Statut** : les écarts détectés lors de la première vérification ont été **corrigés dans les fichiers** `exercises.md`/`solutions.md` (voir § « Corrections appliquées »), puis les 13 TP corrigés ont été **rejoués intégralement** : tous conformes après corrections (W09 : une note affinée sur les namespaces RoleBinding/ServiceAccount ; W14 : commande bonus liveness corrigée avec wrapper `server {}` ; W22 : mode d'échec réseau précisé selon le CNI ; W23 : compteur `Failed` précisé).

**Bilan final : 46 TP vérifiés et corrigés.** Exercices : 36 pleinement OK, 10 PARTIEL (limites d'environnement : kubeadm/etcd absents de k3s, root requis, cluster single-node). Solutions : toutes conformes après corrections, à l'exception des parties kubeadm-specific des TP W17/W19/W28bis/W35/W38 non exécutables sur k3s (mapping k3s documenté dans les fichiers).

## Synthèse

| TP | Exercices | Solutions | Écarts principaux |
|----|-----------|-----------|-------------------|
| W01 pods | PARTIEL | ÉCARTS | `lighttpd` inexistante sur Docker Hub ; état réel `InvalidImageName` (pas ErrImagePull) pour image en majuscules |
| W02 security-context | OK | ÉCART | `CapEff` vide pour un UID non-root : SYS_TIME visible dans `CapBnd`, pas dans `CapEff` (grep CapEff = 0) |
| W03 init containers | PARTIEL | ÉCARTS | nom `W3Test` invalide (RFC 1123 : minuscules) ; postgres sans `POSTGRES_PASSWORD` ne passe jamais en 2/2 |
| W04 pod-logging | OK | CONFORME | `--previous` non restituable par containerd sur ce k3s (limite env., pas une erreur du doc) |
| W05 replicaset | OK | CONFORME | — |
| W06 deployments | OK | ÉCART | variante impérative busybox sans `command` → crash-loop, pas « 3 pods Running » |
| W07 namespaces | OK | CONFORME | ns `dev-team-w07` (adaptation nom) |
| W08 configmaps-secrets | OK | CONFORME | — |
| W09 serviceaccount | OK | CONFORME | Role/RoleBinding de la solution codés en `default` (à replacer dans le ns du SA) |
| W10 manual-scheduling | PARTIEL | CONFORME (contenu) | nœud `worker1` inexistant (single-node) → testé avec `pc-seb` ; le Pod reste Pending comme prévu |
| W11 resource-requirements | OK | CONFORME | OOMKilled / Insufficient cpu vérifiés réellement |
| W12 taints-tolerations | OK | CONFORME | nœud `node1` → `pc-seb` ; NoExecute évince en <6s ; taints restaurés |
| W13 node-selector-affinity | OK | CONFORME | labels nœud ajoutés puis supprimés |
| W14 readiness-liveness | PARTIEL | ÉCARTS | image `k8s.gcr.io/busybox` illisible par containerd ≥2.1 (utiliser `busybox`/`registry.k8s.io`) ; le bonus « remplacer index.html fait échouer la liveness » est faux (HTTP 200 quel que soit le contenu ; il faut un 5xx) |
| W15 labels-selectors | OK | CONFORME | rejet selector≠template.labels vérifié |
| W16 daemonsets | OK | CONFORME | scale DS impossible confirmé |
| W17 static-pods | PARTIEL | CONFORME (syntaxe) | `/var/lib/rancher/k3s/server/manifests` root-only : pas d'écriture possible sans sudo ; dry-run OK ; composants k3s ne sont pas des static pods |
| W18 rolling-updates | OK | ÉCART | conteneur nommé `nginx` (dérivé de l'image) et non `webapp` : `set image deployment/webapp webapp=...` échoue (exercice ET solution) |
| W19 cluster-upgrade | PARTIEL | CONFORME (kubeadm) | kubeadm N/A sur k3s ; équivalent documenté (binaire + restart) ; drain/uncordon réellement testés |
| W20 user-certificate | OK | CONFORME | CSR créée/approuvée/signée réellement, `kubectl auth whoami` OK |
| W21 kubeconfig | OK | CONFORME | kubeconfig de test dans /tmp uniquement |
| W22 network-policies | OK | ÉCARTS | nginx sans `wget` (utiliser busybox/curl) ; test par nom de pod sans Service = NXDOMAIN (pas de DNS pod-level sans svc) ; netpol réellement vérifiées (k3s kube-router) |
| W23 jobs | OK | CONFORME | nuance : `OnFailure` redémarre in-place (pods pas recréés sous nouveau nom) |
| W24 cronjobs | OK | CONFORME | — |
| W25 services | OK | CONFORME | nodePort 30080 hors plage locale (adapté 30380) ; range 30000-32767 exact pour k8s |
| W26 ingress | OK | PARTIEL | `ingressClassName: nginx` inopérant : seule classe `traefik` existe sur k3s (routage OK après adaptation) |
| W27 netpol-recipes | OK | CONFORME | trafic bloqué/autorisé vérifié réellement |
| W28 volumes | OK | CONFORME | hostPath/emptyDir vérifiés côté hôte |
| W28bis admission-controllers | PARTIEL | ÉCART | config k3s root-only (non exécuté) ; mais NamespaceLifecycle, ServiceAccount, DefaultStorageClass, ResourceQuota vérifiés actifs via API ; le message d'erreur cité (admission webhook) ne correspond pas au message réel (Forbidden NamespaceLifecycle) |
| W29 persistent-volumes | OK | NON CONFORME | PVC/PV sans `storageClassName: ""` : DefaultStorageClass injecte `local-path` → provisionnement dynamique au lieu de la liaison statique annoncée (bloquant sur k3s ; corriger le YAML) |
| W30 storage-class | OK | CONFORME | provisioner `minikube-hostpath` inexistant mais non exercé (liaison statique) |
| W31 statefulset | OK | CONFORME | création ordonnée, PVC conservés, DNS stable vérifiés |
| W33 rbac | OK | CONFORME | namespace `default` → ns dédié |
| W34 cluster-role | OK | CONFORME | impersonation vérifiée |
| W35 etcd-backup | PARTIEL | CONFORME (kubeadm) | pas d'etcd sur k3s (kine/sqlite) ; équivalents `k3s etcd-snapshot` documentés ; readyz OK |
| W36 jsonpath | OK | CONFORME | — |
| W37 troubleshooting-apps | OK | CONFORME | 4 pannes créées, diagnostiquées, corrigées, rétablissement vérifié |
| W38 troubleshooting-control-plane | PARTIEL | CONFORME (kubeadm) | static pods N/A (k3s = process unique) ; readyz/livez 37/37 + 35/35 ok ; `componentstatuses` Healthy ; mapping k3s documenté ; rien cassé |
| W39 kustomize | OK | CONFORME (réserves) | `commonLabels` déprécié (fonctionnel) ; `kubectl delete -k ./` exige le cwd du kustomization |
| W40 PDB | OK | NON CONFORME | `kubectl set label` n'existe plus en kubectl 1.36 (`unknown flag: --overwrite`) → utiliser `kubectl label` ; drain single-node remplacé par API d'éviction (HTTP 429 vérifié) |
| W41 priority-class | PARTIEL | CONFORME (réserve) | mise en place metrics-server N/A (déjà embarqué k3s, `top nodes` OK) |
| W42 hpa | OK | CONFORME | `--cpu-percent` déprécié (fonctionne) ; incohérence mineure T8 énoncé (max 8 vs 10) |
| W43 vpa | OK | CONFORME | VPA 1.8.1 installé puis désinstallé ; target/uncappedTarget vérifiés ; mode Auto fonctionne |
| W44 gateway-api | OK | CONFORME | CRDs Gateway API + NGINX Gateway Fabric installés puis retirés ; Gateway PROGRAMMED, routage par Host vérifié (200/404) |
| W45 blue-green | OK | CONFORME | bascule selector vérifiée (endpoints + Server header) |
| W46 canary | OK | CONFORME | répartition ~26-36 % observée vs ~20 % théorique (variance normale) |

## Corrections appliquées dans les fichiers (et re-vérifiées sur le cluster)

1. **W01** : image `lighttpdWRONG`→`lighttpd-wrong` (ErrImagePull), T5 → `httpd` ; note sur `InvalidImageName` pour les majuscules ; note `lighttpd` inexistante sur Docker Hub.
2. **W02** : T4 corrigée — vérifier SYS_TIME via `CapBnd` quand `runAsUser` non-root (CapEff vide) ; cas root documenté.
3. **W03** : `W3Test`→`w3test` (RFC 1123) ; `POSTGRES_PASSWORD` ajouté au conteneur postgres ; note sur l'état 1/2 sans password.
4. **W06** : note sur la variante impérative busybox sans `command` (crash-loop) et le conflit `spec.selector: field is immutable`.
5. **W09** : note sur les namespaces Role/RoleBinding/subjects (précision : `subjects[].namespace` peut être cross-namespace, doit pointer vers le SA réel).
6. **W14** : image `k8s.gcr.io/busybox`→`busybox` (registre déprécié, manifests v1 rejetés par containerd 2.x) ; bonus liveness corrigé — un remplacement de `index.html` ne fait pas échouer un httpGet (toujours 200), il faut répondre 5xx via `server { location = / { return 500; } }` + reload.
7. **W18** : conteneur nommé `nginx` (pas `webapp`) après `create deployment --image=nginx:1.19` → `set image deployment/webapp nginx=nginx:1.21` (exercice + solution + YAML T4).
8. **W22** : client `busybox` (wget absent de nginx) ; Étape 2 testée par IP du pod (pas de DNS sans Service) ; mode d'échec précisé (connection refused sur k3s/kube-router, timeout sur Calico/Cilium) ; note : supprimer deny-all avant l'Étape 3.
9. **W23** : précision OnFailure (redémarrage in-place, Failed=0) vs Never (nouveaux pods).
10. **W26** : `ingressClassName: traefik` sur ce cluster (pas de classe `nginx`).
11. **W28bis** : message d'erreur réel du plugin NamespaceLifecycle (pas d'admission webhook) ; équivalent k3s documenté (config.yaml + restart).
12. **W29** : `storageClassName: ""` ajouté aux PVC (sinon DefaultStorageClass → provisionnement dynamique local-path au lieu de la liaison statique).
13. **W39** : `commonLabels` marqué déprécié (préférer `labels:` + `includeSelectors: false`) ; `kubectl delete -k ./` exige le cwd du kustomization.
14. **W40** : `kubectl set label` (supprimé de kubectl) → `kubectl label` ; note sur le drain single-node vs API d'éviction.
15. **W42** : `--cpu-percent` déprécié (alternative `--cpu=50%`) ; incohérence T8 levée (MAXPODS 8 après T3, 10 après T6).
16. **W25** : note sur la plage nodePort (30000-32767).

## Corrections recommandées dans les solutions (bloquantes ou trompeuses)

*(Toutes appliquées — conservé pour historique de la première passe.)*

1. **W29** : ajouter `storageClassName: ""` au PVC (sinon provisionnement dynamique local-path sur k3s).
2. **W40** : remplacer `kubectl set label deployment/webapp ... --overwrite` par `kubectl label deployment/webapp app=webapp --overwrite` (sous-commande supprimée).
3. **W01** : image `lighttpd` inexistante sur Docker Hub (utiliser `nginx`/`httpd`) ; T4 produit `InvalidImageName` (majuscules interdites), pas `ErrImagePull`.
4. **W03** : renommer `W3Test` → `w3test` ; ajouter `POSTGRES_PASSWORD` au conteneur postgres.
5. **W14** : remplacer `k8s.gcr.io/busybox` (registre déprécié + manifest schema-1 rejeté par containerd 2.x) ; corriger le bonus liveness (contenu différent = toujours HTTP 200, pas de redémarrage).
6. **W18** : conteneur nommé `nginx` (pas `webapp`) après `create deployment --image=nginx:1.19` → `set image deployment/webapp nginx=nginx:1.21`.
7. **W26** : `ingressClassName: traefik` sur ce cluster (pas de classe `nginx`).
8. **W02** : vérifier SYS_TIME via `CapBnd` quand `runAsUser` non-root est positionné.
9. **W22** : utiliser busybox/curl pour les tests clients ; les pods seuls sans Service n'ont pas d'entrée DNS.
10. **W28bis** : remplacer le message « admission webhook » cité par le message réel du plugin NamespaceLifecycle (Forbidden … being terminated).

## Limites d'environnement (non dues aux documents)

- Cluster **single-node** : W10 (`worker1`), W19 (worker upgrade), W38 (kubelet worker) non exécutables ; adaptés ou documentés.
- **k3s ≠ kubeadm** : W17/W19/W28bis/W35/W38 partiellement non applicables (pas de static pods apiserver, pas d'etcd, config admission root-only) — équivalents k3s documentés dans les rapports.
- **Root requis** pour : manifests static pods k3s, crictl, k3s etcd-snapshot, config.yaml k3s.
- Résidu hôte mineur : `/var/log/conteneur-logs` (hostPath W28, suppression root-only).
- Kubeconfigs réels (`~/.kube/config`, `~/.kube/config-k3s`) jamais modifiés.

## État final du cluster

- 4 namespaces d'origine uniquement (`default`, `kube-node-lease`, `kube-public`, `kube-system`), tous les namespaces de TP supprimés.
- Aucun taint/label résiduel sur `pc-seb` (taints : vide, identique à l'état initial).
- Tous les pods `kube-system` Running (coredns, traefik, metrics-server, local-path, svclb) ; `readyz` 37/37 ok.
- VPA et Gateway API/NGF installés pour W43/W44 puis entièrement désinstallés (0 CRD résiduel).
