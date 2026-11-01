# W02 : SecurityContext — Exercices

## Tâche 1 — Pod s'exécutant sous un utilisateur spécifique
Créez un Pod nommé `hello` exécutant l'image `busybox` qui lance la commande `tail -f /dev/null`, avec le conteneur s'exécutant sous l'utilisateur `1010` (`runAsUser` au niveau du Pod).

## Tâche 2 — Quel utilisateur exécute le processus ?
Déterminez quel utilisateur exécute le processus à l'intérieur du Pod.
Indice : `kubectl exec -it hello -- ps aux`

## Tâche 3 — Déplacer runAsUser au niveau du conteneur
Modifiez le manifest du Pod et déplacez `runAsUser: 1010` du `securityContext` au niveau du Pod vers le `securityContext` au niveau du conteneur. ⚠️ `securityContext` est immuable sur un Pod existant : `apply`/`patch` seront rejetés — supprimez le Pod puis recréez-le avec le manifest modifié.

- Quel utilisateur exécute le processus maintenant ?
- Quelle est la différence entre un `securityContext` au niveau du Pod et au niveau du conteneur ?

## Tâche 4 — Ajouter une capability
Ajoutez la capability `SYS_TIME` au conteneur du Pod `hello` (`securityContext.capabilities` au niveau du conteneur).

- Vérifiez que la capability a été appliquée : `kubectl exec -it hello -- sh` puis `cat /proc/1/status | grep Cap`
