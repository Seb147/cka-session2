# W39: Kustomize — Solutions

## Exercice 1

```
# base/kustomization.yaml
resources:
- deployment.yaml
- service.yaml
commonLabels:            # déprécié en kustomize v5 (warning à chaque build) : préférer `labels:` avec `includeSelectors: false`
  env: dev
```
> ⚠️ `commonLabels` ajoute `env` **dans les selectors** (`matchLabels`) des Deployment/Service ; si l'intention est de ne labelliser que les métadonnées, utilisez `labels: {includeSelectors: false}`. ⚠️ Depuis kustomize v5.5 (kubectl ≥ 1.35), le transformer `labels` **ne labellise plus les pod templates par défaut** — seuls les `metadata.labels` des ressources ; pour labelliser aussi les pods, ajoutez `fields: [{path: spec/template/metadata/labels, create: true}]`.
```yaml
# base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deploy
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx
```
```yaml
# base/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx-svc
spec:
  selector:
    app: nginx
  ports:
  - port: 80
```

### Tâche 1
```bash
kustomize build base/ | kubectl apply -f -
kubectl apply -k base/       # kustomize intégré, même effet
```

### Tâche 2
```bash
kubectl delete -k ./
```
> Le chemin `./` doit contenir un `kustomization.yaml` : lancez la commande depuis le répertoire `base/` (ou passez `kubectl delete -k base/`).

### Tâche 3 (Kustomize v5+ : `labels` avec `includeSelectors: false`)
```yaml
labels:
- pairs:
    env: dev
  includeSelectors: false
```
Pour supprimer entièrement le label, retirez le bloc transformer de `kustomization.yaml`, puis réappliquez et comparez :
```bash
kustomize build base/ | kubectl diff -f -   # affiche les changements
kubectl apply -k base/
```

## Exercice 2

```yaml
# overlays/dev/kustomization.yaml
namespace: nskusto
namePrefix: dev-
resources:
- ../../base
patches:
- path: patch.yaml
images:
- name: nginx
  newTag: "1.19"
commonLabels:
  env: dev
```
`patch.yaml` doit être un patch strategic-merge **complet** (sinon kustomize v5 échoue avec « unable to parse SM or JSON patch ») :
```yaml
# overlays/dev/patch.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deploy
spec:
  replicas: 1
```
> ⚠️ Si le Deployment de la base a été créé avec `commonLabels`, passer à `labels: {includeSelectors: false}` modifie le selector (`spec.selector` immuable) : supprimez et recréez le Deployment.

```yaml
# overlays/prod/kustomization.yaml
namespace: nskusto
namePrefix: prod-
resources:
- ../../base
patches:
- path: patch.yaml
images:
- name: nginx
  newTag: "1.21"
commonLabels:
  env: prod
```

### Tâche 4
```bash
kustomize build overlays/dev/    # image nginx:1.19, réplicas 1, env=dev
kustomize build overlays/prod/   # image nginx:1.21, réplicas 3, env=prod
```

### Tâche 5
```bash
kubectl apply -k overlays/dev/
kubectl apply -k overlays/prod/
kubectl get deploy -n nskusto
```

### Tâche 6
```bash
kustomize build overlays/dev/ | kubectl delete -f -
```
