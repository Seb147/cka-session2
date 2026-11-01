# W10 : Manual Scheduling — Exercices

## Tâche 1 — Placer un Pod sur un nœud spécifique
Placez un Pod sur le nœud `worker1` **sans** passer par le scheduler, en renseignant directement le champ `nodeName` dans la spec du Pod.

- Nom du Pod : `manual-pod`
- Image : `nginx`
- Nom du nœud : `worker1`

## Tâche 2 — Vérification
- Vérifiez sur quel nœud s'exécute le Pod : `kubectl get pod manual-pod -o wide`
- Confirmez le champ `nodeName` : `kubectl get pod manual-pod -o yaml | grep nodeName`

## Tâche 3 — Question
Pourquoi `nodeName` est-il considéré comme du placement manuel ? Quelle est la principale différence entre définir `nodeName` et utiliser un `nodeSelector` ?
