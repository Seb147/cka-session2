# W13 : Node Selector & Node Affinity — Exercices

## Partie 1 — Node Selector

### Tâche 1 — Ajouter un label au nœud
Ajoutez le label `disktype=ssd` au nœud de votre choix :

```bash
kubectl label nodes <node-name> disktype=ssd
```

### Tâche 2 — Configurer le Pod
Dans un manifest de Pod nommé `mypod` (image `nginx`), spécifiez le node selector pour que le Pod soit placé **uniquement** sur les nœuds portant le label `disktype=ssd`.

- Vérifiez avec `kubectl get pods -o wide`.

## Partie 2 — Node Affinity

### Tâche 3 — Affinité required
Créez un Pod avec une règle d'**affinité** de nœud de type `requiredDuringSchedulingIgnoredDuringExecution` correspondant aux nœuds dont le label `environment` vaut `production`.

### Tâche 4 — Affinité preferred
Créez un Pod avec une règle d'**affinité** de nœud de type `preferredDuringSchedulingIgnoredDuringExecution` préférant les nœuds labellisés `environment=dev`.

### Tâche 5 — Questions
- Quelle est la différence entre l'affinité `required...` et `preferred...` ?
- Que signifie `IgnoredDuringExecution` ?
- Que peut exprimer la node affinity que `nodeSelector` ne peut pas exprimer ?
