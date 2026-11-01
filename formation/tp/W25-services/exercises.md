# W25 : Services — Exercices

## Tâche 1 — Créer un pod
Créez un pod nommé `web-server` exécutant `nginx` avec le label `app=web`.

## Tâche 2 — Créer un Service (2 méthodes)
Créez un Service nommé `web-service` exposant le pod sur le port 80 :

- Méthode 1 : impérative, avec `kubectl expose`
- Méthode 2 : déclarative, dans un fichier YAML (NodePort ou ClusterIP)

## Tâche 3 — Tester avec curl
Récupérez l'adresse IP du Service :

```bash
kubectl get service
curl http://<service_ip>
```

## Tâche 4 — Tester avec un curlPod
Créez un `curlpod` (image `curlimages/curl`) et testez le Service depuis l'intérieur du cluster :

```bash
kubectl exec -it curlpod -- /bin/sh
curl http://<service_ip>
curl http://web-service          # le nom DNS fonctionne aussi
```

## Tâche 5 — Questions
- Quelles sont les différences entre les types de Service `ClusterIP`, `NodePort` et `LoadBalancer` ?
- Comment le Service sait-il vers quels pods router le trafic ?
