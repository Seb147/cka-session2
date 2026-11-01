# W28: Volumes — Exercices

## Partie 1 — hostPath

### Tâche 1 — Créer un Pod avec un volume hostPath
Créez un Pod nommé `pod-logger` avec l'image `busybox` :

- volume hostPath : chemin `/var/log/conteneur-logs` sur l'hôte, `directoryOrCreate`
- montez-le dans `/var/log` dans le conteneur

Exécutez le script suivant dans le conteneur :

```yaml
command:
- /bin/sh
- -c
- >
  while true; do
    date >> /var/log/conteneur-logger.log;
    sleep 1;
  done
```

### Tâche 2 — Vérifier sur l'hôte
Vérifiez les logs dans le répertoire sur la machine hôte :

```bash
ls /var/log/conteneur-logs
cat /var/log/conteneur-logs/conteneur-logger.log
```

## Partie 2 — emptyDir

### Tâche 3 — Créer un Pod avec un volume emptyDir
Créez un Pod nommé `pod-mystere` avec l'image `nginx` :

- volume emptyDir nommé `volume-cachette`
- `mountPath: /usr/share/nginx/html`

### Tâche 4 — Vérification
```bash
kubectl describe pod pod-mystere   # Section Volumes : volume-cachette (emptyDir)
```

## Questions
- Quelle est la durée de vie d'un volume `emptyDir` ? D'un volume `hostPath` ?
- Quel est le risque de `hostPath` concernant l'ordonnancement ?
