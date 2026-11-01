# W28: Volumes — Solutions

## Partie 1

### Tâche 1
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: pod-logger
spec:
  containers:
  - name: logger
    image: busybox
    command:
    - /bin/sh
    - -c
    - >
      while true; do
        date >> /var/log/conteneur-logger.log;
        sleep 1;
      done
    volumeMounts:
    - name: log-volume
      mountPath: /var/log
  volumes:
  - name: log-volume
    hostPath:
      path: /var/log/conteneur-logs
      type: DirectoryOrCreate
```

### Tâche 2
```bash
ls /var/log/conteneur-logs
cat /var/log/conteneur-logs/conteneur-logger.log
# un horodatage par seconde, écrit directement sur le système de fichiers du nœud
```

## Partie 2

### Tâche 3
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: pod-mystere
spec:
  containers:
  - name: nginx
    image: nginx
    volumeMounts:
    - name: volume-cachette
      mountPath: /usr/share/nginx/html
  volumes:
  - name: volume-cachette
    emptyDir: {}
```

### Tâche 4
```bash
kubectl describe pod pod-mystere
# Volumes : volume-cachette -> Type : EmptyDir (un répertoire temporaire qui partage la durée de vie d'un Pod)
```

## Questions
- `emptyDir` vit autant que le **Pod** (effacé lorsque le Pod est supprimé, survit aux redémarrages des conteneurs). `hostPath` vit autant que le **nœud** — les données restent sur le système de fichiers du nœud.
- Risques de `hostPath` : l'ordonnanceur ne vérifie pas si le chemin référencé existe (sauf si `type:` est défini), les données sont locales au nœud donc un Pod replanifié perd ses données, et cela peut exposer des fichiers sensibles de l'hôte — un problème de sécurité.
