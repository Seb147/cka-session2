# W41: PriorityClass — Exercices

## Mise en place — Installer le metrics-server

1. Installez le metrics-server :
```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

2. Éditez le Deployment :
```bash
kubectl edit deployment metrics-server -n kube-system
```

3. Repérez le conteneur `metrics-server` (`spec.template.spec.containers` → `name: metrics-server`).

   **Modification essentielle** : le manifeste officiel contient déjà les args `--cert-dir=/tmp` et `--secure-port=4443`, ainsi que les `ports`/`probes` sur le port 4443 (rien à y changer). Il faut **ajouter** les deux args suivants à la liste `args:` existante, pour que le metrics-server accepte les certificats kubelet auto-signés (sinon `kubectl top` échoue avec une erreur TLS) :

```yaml
    args:
    - --cert-dir=/tmp
    - --secure-port=4443
    - --kubelet-insecure-tls                                       # <-- à ajouter
    - --kubelet-preferred-address-types=InternalIP,ExternalIP,Hostname   # <-- à ajouter
    - --metric-resolution=15s                                      # optionnel : rafraîchit les métriques toutes les 15s au lieu de 60s
```

   À titre de référence, le conteneur complet ressemble à ceci (les `ports`/`probes` sont normalement déjà corrects dans le manifeste officiel) :

```yaml
spec:
  containers:
  - name: metrics-server
    args:
    - --cert-dir=/tmp
    - --secure-port=4443
    - --kubelet-insecure-tls
    - --kubelet-preferred-address-types=InternalIP,ExternalIP,Hostname
    - --metric-resolution=15s
    ports:
    - name: https
      containerPort: 4443
      protocol: TCP
    livenessProbe:
      httpGet:
        path: /livez
        port: 4443
        scheme: HTTPS
    readinessProbe:
      httpGet:
        path: /readyz
        port: 4443
        scheme: HTTPS
```

4. Sauvegardez : le Pod redémarre automatiquement.

Vérification (après ~30-60 s, le temps que le Pod redémarre et collecte les métriques) : `kubectl top nodes` doit afficher les métriques CPU/mémoire.

## Tâche 1 — Créer une PriorityClass
Créez une PriorityClass nommée `high-priority` avec :

- value : `1000000`
- `globalDefault: false`
- description : "This priority class should be used for critical pods only."

Créez une autre PriorityClass `low-priority` avec la valeur `100`.

## Tâche 2 — Utiliser la PriorityClass
Créez deux Pods `critical-app` et `normal-app` (image `nginx`) utilisant respectivement `high-priority` et `low-priority`.

## Tâche 3 — Vérifier
```bash
kubectl get priorityclass
kubectl get pod critical-app -o jsonpath='{.spec.priorityClassName}{"\n"}{.spec.priority}'
```

## Tâche 4 — Questions
- Que se passe-t-il pour un Pod de faible priorité lorsque le cluster manque de ressources et qu'un Pod de haute priorité est en attente (pending) ?
- Que change `preemptionPolicy: Never` ?
