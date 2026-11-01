# W39: Kustomize — Exercices

## Mise en place
```bash
kubectl create ns nskusto
kubectl config set-context --current --namespace=nskusto
```

## Exercice 1 — Overlay de base

Créez la structure suivante :

```
base/
 ├── deployment.yaml
 ├── service.yaml
 ├── kustomization.yaml
```

Le deployment/service utilisent l'image `nginx` et un label `env: dev`.

### Tâche 1 — Appliquer avec kustomize
Construisez et appliquez la base :
```bash
kustomize build base/ | kubectl apply -f -
# ou directement :
kubectl apply -k base/
```

### Tâche 2 — Supprimer les ressources
```bash
kubectl delete -k ./
```

### Tâche 3 — Retirer un label
Modifiez `kustomization.yaml` pour **retirer** le label `env: dev` (par exemple avec un transformer `labels`/`patches`), puis reconstruisez et réappliquez :
```bash
kustomize build base/ | kubectl apply -f -
kubectl apply -k base/
```
Observez les changements sur les ressources déployées.

## Exercice 2 — Overlays dev/prod

Créez la structure suivante :

```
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
```

- `overlays/dev` : image `nginx:1.19`, 1 réplique, label `env: dev`
- `overlays/prod` : image `nginx:1.21`, 3 répliques, label `env: prod`

### Tâche 4 — Construire les deux overlays
```bash
kustomize build overlays/dev/
kustomize build overlays/prod/
```
Vérifiez les différences dans les manifests rendus.

### Tâche 5 — Appliquer les deux
```bash
kubectl apply -k overlays/dev/
kubectl apply -k overlays/prod/
```

### Tâche 6 — Nettoyage
```bash
kustomize build overlays/dev/ | kubectl delete -f -
```
