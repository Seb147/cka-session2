# W37: Dépannage d'applications — Solutions (méthodologie)

## Tâche 1 — describe
```bash
kubectl describe pod -n troubleshooting-exercise
```
`Events:` révèle les pannes classiques :
- `ErrImagePull` / `ImagePullBackOff` → nom/tag d'image erroné, registre privé sans identifiants.
- `CrashLoopBackOff` → l'application plante au démarrage (consultez les logs).
- `CreateContainerConfigError` → clé ConfigMap/Secret manquante.
- Échecs de probes → `path`/`port` incorrects dans les probes liveness/readiness.

## Tâche 2 — logs
```bash
kubectl logs -n troubleshooting-exercise -l app=myapp
kubectl logs ... --previous    # logs de l'instance qui a planté
```
Typique : variable d'environnement manquante, hôte de base de données erroné, identifiants incorrects.

## Tâche 3 — exec
```bash
kubectl exec -it -n troubleshooting-exercise <pod> -- /bin/sh
env                       # les variables attendues sont-elles définies et correctes ?
nslookup <service>        # le DNS fonctionne-t-il ?
wget -O- http://<svc>:<port>   # le service est-il joignable ?
```

## Tâche 4 — service
```bash
kubectl get svc -n troubleshooting-exercise
kubectl get endpoints -n troubleshooting-exercise
```
- Endpoints vides → le selector ne correspond pas aux labels des pods, ou les pods ne sont pas Ready.
- Connection refused → le `targetPort` du Service ne correspond pas au port du conteneur.

## Tâche 5 — secrets
```bash
kubectl get secrets -n troubleshooting-exercise -o yaml
```
Vérifiez que les clés référencées par `secretKeyRef` existent. Un nom de clé erroné provoque `CreateContainerConfigError` ; une valeur erronée provoque des erreurs d'authentification à l'exécution.

## Résumé des corrections typiques
| Symptôme | Vérification | Correction |
|---|---|---|
| ImagePullBackOff | nom/tag de l'image | corriger la référence d'image |
| CreateContainerConfigError | secretKeyRef/configMapKeyRef | ajouter la clé manquante (⚠️ sur un Pod nu, `env`/`secretKeyRef` sont immuables : supprimez et recréez le Pod ; sur un Deployment, le patch du template suffit) |
| Service inaccessible | selector/targetPort/endpoints | aligner les labels et les ports |
| CrashLoopBackOff | logs --previous | corriger la configuration/env de l'application |
