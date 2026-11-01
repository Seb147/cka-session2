# W08 : ConfigMaps & Secrets — Exercices

## Tâche 1 — ConfigMap à valeur unique
Créez une ConfigMap nommée `single-value-config` avec les entrées suivantes :

- `app_name` : `MyApp`
- `version` : `1.0.0`

Créez un Pod (`mypod`) avec un conteneur (`mycontainer`, image `busybox`) qui utilise **uniquement** la valeur `app_name` de cette ConfigMap comme variable d'environnement `APP_NAME`, l'affiche avec `echo $APP_NAME`, puis se termine.

Vérifiez le résultat avec :
```bash
kubectl logs pod/mypod mycontainer
```

## Tâche 2 — ConfigMap complète en variables d'environnement
Créez une ConfigMap nommée `full-config` (en ligne de commande) avec les entrées suivantes :

- `database_url` : `http://database.example.com`
- `api_endpoint` : `http://api.example.com/v1`
- `retry_times` : `5`

Créez un Pod `full-config-pod` qui utilise l'**intégralité** de la ConfigMap comme variables d'environnement (`envFrom`). À l'intérieur du Pod, listez toutes les variables d'environnement et vérifiez que toutes les valeurs de la ConfigMap sont présentes.

```bash
kubectl exec -it full-config-pod -- /bin/sh
env
```

## Tâche 3 — Secret
1. Utilisez `kubectl create secret` pour créer un Secret nommé `db-secret` stockant un nom d'utilisateur (`db-user` / valeur `admin`) et un mot de passe (`db-pass` / valeur `s3cr3t`).
2. Créez un fichier YAML pour un Pod `secret-pod` qui utilise les valeurs du Secret comme variables d'environnement `DB_USER` et `DB_PASS`.
3. Vérifiez à l'intérieur du Pod :

```bash
kubectl exec -it secret-pod -- /bin/sh
env | grep DB_
```
