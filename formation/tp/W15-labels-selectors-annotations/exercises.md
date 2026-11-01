# W15 : Labels, Selectors & Annotations — Exercices

## Tâche 1 — Créer un Pod avec des labels
Créez un Pod nommé `mypod` avec l'image `nginx` et les labels suivants :

- `app=web`
- `env=development`

Aide impérative :
```bash
kubectl run mypod --image=nginx --restart=Never --labels=app=web,env=development
```

## Tâche 2 — Filtrer les Pods avec des selectors
Utilisez une commande `kubectl` pour lister tous les Pods ayant le label `app=web`.

## Tâche 3 — Modifier des labels
Changez le label `env=development` de `mypod` en `env=production`, puis listez les Pods avec `env=production`.

## Tâche 4 — Labels et selectors en YAML
Créez un fichier YAML pour un **ReplicaSet** qui maintient 3 réplicas de Pods avec l'image `nginx`, avec les labels de Pod :

- `app=nginx`
- `environment=production`

## Tâche 5 — Annotations
Ajoutez l'annotation `description=Training pod` à `mypod`. Où pouvez-vous la voir ?

## Tâche 6 — Questions
- Quelle est la différence entre un label et une annotation ?
- Que se passe-t-il si le `selector` d'un ReplicaSet ne correspond pas aux labels de son `template` ?
