# W14 : Sondes Readiness et Liveness — Exercices

## Tâche 1 — Sonde readiness
Configurez une **sonde readiness** (sonde de disponibilité) pour un Pod avec :

- image : `busybox` (ou `registry.k8s.io/busybox` — l'ancien registre `k8s.gcr.io` est déprécié et ses manifests v1 sont rejetés par containerd ≥ 2.1)
- nom du conteneur : `readiness-demo-container`
- type de sonde : `exec`, commande : `cat /tmp/ready`
- initialDelay : 5s, period : 5s

Le conteneur doit d'abord tenter de faire `cat /tmp/ready` (le fichier n'existe pas au démarrage), puis le créer au bout de 30 secondes :

```yaml
command:
- sh
- -c
- cat /tmp/ready; sleep 30; touch /tmp/ready; sleep 3600
```

- Vérifiez la transition avec `kubectl describe pod readiness-demo` et `kubectl get pods` (`READY` passe de `0/1` à `1/1` après ~30 s).

## Tâche 2 — Sonde liveness
Déployez un Pod exécutant un conteneur basé sur l'image `nginx`.
Configurez une **sonde liveness** (sonde de vivacité) qui redémarre le conteneur si le serveur Nginx ne répond pas sur le port 80 :

- type de sonde : `httpGet`, path : `/`, port : `80`
- initialDelay : 10s, period : 5s

- Vérifiez la sonde avec `kubectl describe pod <nom>` (section Liveness).
- Bonus : faites échouer la sonde en faisant répondre nginx avec un code d'erreur (par exemple `return 500;` via `kubectl exec`, puis `nginx -s reload`) et observez le redémarrage du conteneur (`kubectl get pods -w`).
  Attention : remplacer simplement le contenu de `index.html` ne fait pas échouer la sonde — un `httpGet` juge la réponse par son code HTTP, et un contenu quelconque renvoyé avec un 200 reste « réussi ».
