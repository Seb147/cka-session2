# Exécutabilité des TP — par environnement

**Date** : 2026-11-02 — vérification exhaustive jouée sur les deux clusters (chaque tâche de chaque `exercises.md` exécutée, chaque `solutions.md` appliqué et confronté au résultat annoncé ; fichiers corrigés en conséquence).

| Environnement | Version | Nœuds | Config d'accès |
|---|---|---|---|
| **k3s local (WSL)** | v1.36.5+k3s1 | 1 (`pc-seb`, control-plane) — Traefik, metrics-server, local-path provisioner embarqués | `/etc/rancher/k3s/k3s.yaml` |
| **EKS** | v1.37.1 (EKS) | 3 workers gérés AWS — VPC CNI (+ policy agent), Traefik, metrics-server, EBS gp2 | `~/.kube/config` |

**Légende** : ✅ exécutable tel quel · 🔧 exécutable avec l'adaptation indiquée · ◐ partiel (tâches concernées précisées) · ❌ non exécutable sur cet environnement

---

## k3s local (WSL) — 39 pleinement exécutables, 3 partiels, 4 non exécutables

| TP | Exercices | Solutions | Notes / adaptations |
|---|---|---|---|
| W01 pods | ✅ | ✅ | Bonus image majuscules observable uniquement via YAML (`kubectl run` rejette côté client) |
| W02 security-context | 🔧 | ✅ | T3/T4 : `securityContext` immuable → delete + recréation (documenté) |
| W03 init containers | ✅ | ✅ | Nom `W3Test` de l'énoncé rejeté (RFC 1123) — utiliser des minuscules |
| W04 pod logging | ✅ | ✅ | `logs --previous` non restituable par containerd (note documentée) |
| W05 replicaset | ✅ | ✅ | — |
| W06 deployments | ✅ | ✅ | Les 2 mises en garde (busybox sans commande, selector immuable) validées |
| W07 namespaces | ✅ | ✅ | 🔧 kubeconfig `/etc/rancher/k3s/k3s.yaml` non inscriptible → copier en `/tmp` pour le `set-context --current` |
| W08 configmaps-secrets | ✅ | ✅ | `env \| grep DB_` corrigé et fonctionnel |
| W09 serviceaccount | ✅ | ✅ | 🔧 Role/RoleBinding dans le NS dédié (et non `default`) |
| W10 manual scheduling | 🔧 | ✅ | `nodeName: pc-seb` (placeholder `worker1` à remplacer) |
| W11 resource requirements | ✅ | ✅ | — |
| W12 taints-tolerations | ✅ | ✅ | Vérifié sur le nœud unique : NoSchedule bloque, NoExecute évince, toleration+nodeSelector place (remettre le nœud en état ensuite) |
| W13 node-selector-affinity | ✅ | ✅ | `affinity-required` Pending sans label (comportement attendu, mono-nœud) |
| W14 probes | ✅ | ✅ | — |
| W15 labels-selectors | ✅ | ✅ | — |
| W16 daemonsets | ✅ | ✅ | YAML corrigé (command quoté) s'applique tel quel ; 1 pod (nœud unique) |
| W17 static pods | ❌ | ✅* | Répertoire de manifests kubelet réservé à root ; nécessite un cluster kubeadm |
| W18 rolling updates | ✅ | ✅ | 🔧 Supprimer le sous-bloc `rollingUpdate:` quand on passe en `Recreate` |
| W19 cluster upgrade | ❌ | ✅* | Upgrade k3s via script d'installation, pas kubeadm |
| W20 user certificate | ✅ | ✅ | **Fonctionne intégralement sur k3s** (le contrôleur de signature CSR est présent) : certificat émis, `Subject: CN=devops, O=devops` |
| W21 kubeconfig | ✅ | ✅ | Test final → `Error from server (Forbidden)` exactement conforme (certificat client accepté sur k3s) |
| W22 network policies | ✅ | ✅ | Policies réellement appliquées (netpol-controller k3s) ; échec en *connection refused* ; deny-all à supprimer dès l'Étape 2 ; `dragon` en `curlimages/curl` |
| W23 jobs | ✅ | ✅ | — |
| W24 cronjobs | ✅ | ✅ | — |
| W25 services | ✅ | ✅ | NodePort testable depuis le host (WSL) |
| W26 ingress | ✅ | ✅ | `ingressClassName: traefik` — routage vérifié (HTTP 200 via localhost:80) |
| W27 NP recipes | ✅ | ✅ | Recette 02 validée ; OU logique dans `from` vérifié |
| W28 volumes | ✅ | ✅ | hostPath vérifié sur le FS hôte |
| W28bis admission controllers | ◐ | ✅* | Étape 2 vérifiable (NamespaceLifecycle actif) ; Étapes 1/3/4 : config k3s via `/etc/rancher/k3s/config.yaml`, root requis |
| W29 persistent volumes | ✅ | ✅ | `storageClassName: ""` indispensable ; Retain → Released vérifié |
| W30 storage class | ✅ | ✅ | Provisioner minikube absent mais liaison statique du PV pré-créé fonctionnelle |
| W31 statefulset | 🔧 | ✅ | 🔧 `storageClassName: local-path` (la ligne `gp2` du fichier est orientée EKS ; sur k3s elle est même facultative, DefaultStorageClass injecte local-path) |
| W33 rbac | ✅ | ✅ | Impersonation vérifiée (`can-i` par `--as`) |
| W34 cluster-role | ✅ | ✅ | ClusterRole/Binding à préfixer (cluster-scoped) puis nettoyer |
| W35 etcd backup | ❌ | ✅* | etcd k3s accessible à root uniquement (`/var/lib/rancher/k3s/server/db/`, certs `server/tls/etcd/`) ; chemins différents de kubeadm |
| W36 jsonpath | ✅ | ✅ | 🔧 NS dédié au lieu de `test-backup` ; note python:3.9 sans commande (crash-loop, sans impact) |
| W37 troubleshooting apps | ✅ | ✅ | Scénario cassé à recréer soi-même selon l'énoncé (aucun manifest fourni) |
| W38 troubleshooting control-plane | ❌ | ✅* | Composants k3s non static-pods ; config via `/etc/rancher/k3s/config.yaml` + `systemctl restart k3s`, root requis |
| W39 kustomize | ✅ | ✅ | `kubectl -k` (kustomize v5.7 intégré) ; `patch.yaml` complet requis ; `commonLabels` → selectors |
| W40 pod-disruption-budget | ✅ | ✅ | Éviction via API `policy/v1` (drain inutile sur nœud unique) ; 429 immédiat vérifié |
| W41 priority class | ✅ | ✅ | `preemptionPolicy` rejeté dans le Pod dès 1.36 → sur la PriorityClass (immuable) |
| W42 hpa | ✅ | ✅ | metrics-server embarqué opérationnel |
| W43 vpa | ✅ | ✅ | Installation VPA 1.8.1 nécessaire (puis désinstallation) ; updater protégé par minReplicas |
| W44 gateway api | ✅ | ✅ | Installation CRDs Gateway API + NGINX Gateway Fabric ; Gateway Programmed, HTTPRoute testé (HTTP 200 via NodePort 30080) |
| W45 blue-green | ✅ | ✅ | Bascule par patch du sélecteur vérifiée (Server: nginx/1.22 ↔ 1.23) |
| W46 canary | ✅ | ✅ | Répartition ~20 % vérifiée ; distinction via header `Server` |

\* *La solution reste correcte pour un cluster kubeadm ; des notes d'environnement (k3s/EKS) sont intégrées dans les fichiers.*

---

## EKS — 36 pleinement exécutables, 7 partiels, 3 non exécutables

| TP | Exercices | Solutions | Notes / adaptations |
|---|---|---|---|
| W01 pods | ✅ | ✅ | Bonus via YAML uniquement |
| W02 security-context | 🔧 | ✅ | T3/T4 : delete + recréation (documenté) |
| W03 init containers | ✅ | ✅ | Nom `W3Test` rejeté (RFC 1123) |
| W04 pod logging | ✅ | ✅ | `logs --previous` non restituable (containerd/EKS) |
| W05 replicaset | ✅ | ✅ | — |
| W06 deployments | ✅ | ✅ | — |
| W07 namespaces | ✅ | ✅ | 🔧 `set-context --current` modifie le kubeconfig (restaurer ensuite) |
| W08 configmaps-secrets | ✅ | ✅ | `env \| grep DB_` corrigé et fonctionnel |
| W09 serviceaccount | ✅ | ✅ | 🔧 Role/RoleBinding dans le NS dédié |
| W10 manual scheduling | 🔧 | ✅ | `nodeName` = IP du nœud (placeholder `worker1`) |
| W11 resource requirements | ✅ | ✅ | Pending `Insufficient cpu/memory` vérifié |
| W12 taints-tolerations | ✅ | ✅ | Vérifié sur 3 workers : NoSchedule/NoExecute/PreferNoSchedule, remise en état des taints effectuée |
| W13 node-selector-affinity | ✅ | ✅ | Labels de nœuds à retirer ensuite (cluster-scoped) |
| W14 probes | ✅ | ✅ | — |
| W15 labels-selectors | ✅ | ✅ | — |
| W16 daemonsets | ✅ | ✅ | YAML corrigé s'applique tel quel ; 3 pods (1/nœud) |
| W17 static pods | ❌ | ✅* | Pas d'accès SSH aux nœuds gérés AWS |
| W18 rolling updates | ✅ | ✅ | 🔧 Supprimer le sous-bloc `rollingUpdate:` avec `Recreate` |
| W19 cluster upgrade | ◐ | ✅* | Tâche 1 (inspection) seule exécutable ; upgrade via `eksctl`/console AWS |
| W20 user certificate | ◐ | ✅* | T1-T2 + approbation OK ; le certificat n'est **jamais émis** (plan de contrôle géré sans contrôleur de signature CSR) |
| W21 kubeconfig | ◐ | ✅* | T1-T3 OK ; T4 sur EKS → `Unauthorized` (401) et non `Forbidden` — l'auth par certificat client n'est pas acceptée par EKS (note documentée) |
| W22 network policies | ✅ | ✅ | Policies réellement appliquées (VPC CNI + policy agent) ; échec en *timeout/hang* ; mettre `--timeout` dans les tests wget/curl |
| W23 jobs | ✅ | ✅ | — |
| W24 cronjobs | ✅ | ✅ | — |
| W25 services | ✅ | ✅ | curl ClusterIP/NodePort depuis un pod (nœuds privés, pas de curl depuis la machine hôte) |
| W26 ingress | ✅ | ✅ | `ingressClassName: traefik` ; routage vérifié via le LoadBalancer ELB (HTTP 200 + page nginx) |
| W27 NP recipes | ✅ | ✅ | Recette 02 validée (timeout observé) |
| W28 volumes | ✅ | ✅ | hostPath vérifié sur le FS du nœud (via pod debug, pas de SSH) |
| W28bis admission controllers | ◐ | ✅* | Étape 2 vérifiée (message exact « because it is being terminated ») ; Étapes 1/3/4 non modifiables sur EKS |
| W29 persistent volumes | ✅ | ✅ | `storageClassName: ""` indispensable (sinon DefaultStorageClass interférerait — ici absent, cf. W31) |
| W30 storage class | ✅ | ✅ | Liaison statique fonctionnelle malgré provisioner minikube absent |
| W31 statefulset | ✅ | ✅ | **Avec `storageClassName: gp2` explicite** (DefaultStorageClass n'injecte rien sur ce cluster) : 3 PVC Bound sur EBS |
| W33 rbac | ✅ | ✅ | `impersonate` = groupe core (corrigé dans les solutions) |
| W34 cluster-role | ✅ | ✅ | ClusterRole/Binding à préfixer puis nettoyer |
| W35 etcd backup | ◐ | ✅* | T1 (workloads) et T3 (suppression) OK ; snapshot/restore impossible (etcd géré AWS) — alternatives : snapshots EBS, Velero |
| W36 jsonpath | ✅ | ✅ | 🔧 NS dédié ; note python:3.9 (crash-loop sans impact) |
| W37 troubleshooting apps | ✅ | ✅ | Scénario cassé à recréer soi-même (5 pannes) ; chaque symptôme/correction observé |
| W38 troubleshooting control-plane | ❌ | ✅* | Plan de contrôle inaccessible (static pods gérés par EKS), pas de SSH |
| W39 kustomize | ✅ | ✅ | `kubectl -k` ; notes selectors/pod-templates kustomize 5.5+ validées |
| W40 pod-disruption-budget | ✅ | ✅ | Éviction via API `policy/v1` : 201 puis 429 immédiat (message verbatim) ; bypass par `delete pod` vérifié |
| W41 priority class | ✅ | ✅ | `preemptionPolicy` rejeté dans le Pod (1.37) → sur la PriorityClass, propagé aux pods |
| W42 hpa | ✅ | ✅ | metrics-server installé ; AbleToScale/ScalingActive True ; patchs 10/60/120 vérifiés |
| W43 vpa | ✅ | ✅ | Installation VPA 1.8.1 ; éviction Updater observée (prévoir ≥ 2 réplicas) ; requests appliqués (100m/250Mi) |
| W44 gateway api | ✅ | ✅ | CRDs Gateway API + NGINX Gateway Fabric installés ; Gateway Programmed, HTTPRoute 200 ; NodePort joignable sur le nœud (localhost) mais filtré entre pods par le SG AWS |
| W45 blue-green | ✅ | ✅ | Bascule instantanée par sélecteur vérifiée |
| W46 canary | ✅ | ✅ | 21 %/79 % sur 100 requêtes ; distinction via header `Server` |

\* *La solution reste correcte pour un cluster kubeadm ; des notes d'environnement (EKS/k3s) sont intégrées dans les fichiers.*

---

## Constats transverses (les deux environnements)

1. **DefaultStorageClass** : inopérant sur ce cluster EKS (PVC sans `storageClassName` → Pending pour toujours) ; fonctionnel sur k3s (`local-path` injecté). Les TP de stockage (W29/W31) fixent donc explicitement le StorageClass.
2. **NetworkPolicies appliquées réellement** sur les deux clusters (VPC CNI policy agent sur EKS, netpol-controller k3s) — mode d'échec différent : *timeout/hang* sur EKS, *connection refused* sur k3s. Toujours mettre un `--timeout` dans les commandes de test.
3. **`kubectl logs --previous`** non restituable sur les deux clusters (containerd : EKS et k3s) — limite documentée dans W04.
4. **Champs immuables** récurrents (pods) : `securityContext` (W02), `nodeName` (W10), `env`/`secretKeyRef` (W37), `serviceAccountName`/`automountServiceAccountToken` (W09), `resources` (W11), `selector` des Deployment/Service (W06/W18/W39) — toutes les corrections sont documentées dans les solutions.
5. **Noms cluster-scoped génériques** (ClusterRole, ClusterRoleBinding, PriorityClass) : à préfixer par TP en cluster partagé.
6. **metrics-server** : déjà opérationnel sur les deux clusters (la mise en place W41 est inutile ici).
7. **Nodes privés** (EKS) : les tests NodePort/Ingress depuis la machine hôte passent par les LoadBalancers (ELB) ou depuis un pod ; sur k3s (WSL) le NodePort est joignable depuis le host.
8. **Clean-up** : chaque TP a été joué dans un namespace dédié (`tp-wXX` / `k3s-tp-wXX`), supprimé après vérification ; VPA, CRDs Gateway API/NGINX et taints retirés ; les deux clusters ont été rendus à leur état initial.
