# W03 : Pods multi-conteneurs & Init Pods — Exercices

## Tâche 1 — Créer un Pod multi-conteneurs avec un conteneur init
Créez un manifest YAML pour un Pod conforme à la spécification suivante :

**Pod :** nom `w3test`

**Conteneur init :**
- nom : `init-myservice`
- image : `busybox`
- commande : `sleep 2` (`sh -c "sleep 2"`)

**Conteneurs principaux :**
- Conteneur 1 : nom `cerise`, image `ubuntu` (sleep pour qu'il reste en vie)
- Conteneur 2 : nom `rubis`, image `postgres` avec la variable d'environnement `POSTGRES_PASSWORD=changeme` (sans elle, postgres s'arrête immédiatement en erreur)

> Rappel : les noms de Pods doivent être des noms de sous-domaine RFC 1123 en minuscules.

## Tâche 2 — Appliquer et inspecter
Appliquez le manifest, puis :
- Vérifiez le statut du Pod avec `kubectl get pods` — que montrent les colonnes `INIT` et `READY` ?
- Vérifiez le statut de chaque conteneur avec `kubectl describe pod w3test`.
- Consultez les logs du conteneur init : `kubectl logs w3test -c init-myservice`.

## Tâche 3 — Ordre d'exécution des conteneurs init
Observez les horodatages `Started`, `Ready` et `ContainersReady` dans `kubectl describe pod w3test`.

- Le conteneur init se termine-t-il avant le démarrage des conteneurs principaux ? Pourquoi ?
- Que se passe-t-il si un conteneur init échoue ?
