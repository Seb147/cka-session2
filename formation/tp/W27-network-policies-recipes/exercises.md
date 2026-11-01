# W27: NetworkPolicies (Recipes) — Exercices

Référence : https://github.com/ahmetb/kubernetes-network-policy-recipes/blob/master/02-limit-traffic-to-an-application.md

## Tâche 1 — Reproduire la mise en place de la recette
Créez les applications d'exemple :

```bash
kubectl run api --image=nginx --labels="app=bookstore,role=api" --expose --port=80
kubectl run frontend --image=nginx --labels="app=webapp,role=frontend" --restart=Never
```

## Tâche 2 — Situation de départ
Depuis le Pod `frontend`, vérifiez que vous pouvez joindre le Service `api` :

```bash
kubectl exec frontend -- curl -s api
```

## Tâche 3 — Limiter le trafic à l'application
Créez une NetworkPolicy afin que **seuls** les Pods portant le label `app=bookstore` (quel que soit le rôle) puissent appeler le Service `api`.

## Tâche 4 — Vérification
- Depuis `frontend` (label `app=webapp`) : la requête doit **échouer / expirer (timeout)**.
- Depuis un Pod labelisé `app=bookstore` (par ex. `kubectl run bookstore-client --image=nginx --labels="app=bookstore"`) : la requête doit **réussir**.

## Tâche 5 — Questions
- Si vous ajoutez une politique **egress** sélectionnant le Pod `frontend` sans autoriser le DNS, qu'est-ce qui casse ?
- Comment autoriser le trafic depuis `app=bookstore` ET depuis un namespace spécifique en même temps ?
