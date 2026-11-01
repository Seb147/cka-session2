# W40: PodDisruptionBudget — Solutions

## Tâche 1
```bash
kubectl create deployment webapp --image=nginx --replicas=4
kubectl label deployment/webapp app=webapp --overwrite
```
> Note : la sous-commande `kubectl set label` n'existe plus dans kubectl ≥ 1.33 ; utilisez `kubectl label`. (Ici le label est de toute façon déjà posé par `create deployment`, la commande est un no-op qui sert de rappel.)

## Tâche 2
```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: webapp-pdb
spec:
  minAvailable: 3
  selector:
    matchLabels:
      app: webapp
```

## Tâche 3
```bash
kubectl drain <node> --ignore-daemonsets
```
La première éviction de Pod réussit (3 sur 4 toujours disponibles). Une tentative d'évincer un second Pod immédiatement après renvoie :
```
Cannot evict pod as it would violate the pod's disruption budget.
```
Le serveur renvoie immédiatement ce refus (`429 TooManyRequests`, pas de retry côté serveur) ; c'est le **client** qui doit retenter la requête jusqu'à ce qu'un Pod de remplacement soit de nouveau Ready.

## Tâche 4
```bash
kubectl get pdb webapp-pdb
# NAME         MIN AVAILABLE   ALLOWED DISRUPTIONS   AGE
# webapp-pdb   3               1                     ...
kubectl describe pdb webapp-pdb
```

## Tâche 5
- Un PDB protège uniquement contre les interruptions **volontaires** (drains, évictions, suppressions initiées par un contrôleur). Les interruptions involontaires (plantage d'un nœud, OOM, panne matérielle) ne sont **pas** empêchées.
- `minAvailable` fixe un nombre absolu (ou un pourcentage) de Pods qui doivent rester disponibles ; `maxUnavailable` fixe le maximum qui peut être indisponible. `maxUnavailable` s'adapte plus élégamment à la croissance du cluster.
- `kubectl delete pod` effectue une **suppression directe** et contourne le PDB ; seule l'**API d'éviction** (utilisée par `kubectl drain`, les Dashboards, etc.) le respecte.
