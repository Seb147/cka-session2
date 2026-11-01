# W26 : Ingress — Exercices

## Mise en place
```bash
export USER=$(whoami)
sed -i -re 's|\$\{USER\}|'"${USER}"'|g' *.yaml   # remplace ${USER} dans tous les fichiers YAML
kubectl create namespace training-${USER}
kubectl config set-context --current --namespace training-${USER}
kubectl create deployment training-${USER}-deploy --image=nginx
kubectl describe pod
```
> Remarque : Ingress nécessite un Ingress controller (par ex. NGINX Ingress Controller, ou `microk8s enable ingress`).

## Tâche 1 — Exposer avec un Service
Avec `kubectl expose`, créez votre premier Service pour le deployment :

```bash
kubectl expose deployment training-${USER}-deploy --port=80 --target-port=80
```

Trouvez l'adresse IP du Service et testez-la avec curl :

```bash
kubectl get service
kubectl describe service
curl http://<ip>
```

## Tâche 2 — Créer un Ingress
Créez un Ingress nommé `training-ingress` qui route le trafic HTTP (chemin `/`) de l'hôte `training.example.com` vers le Service `training-${USER}-deploy` sur le port 80.

## Tâche 3 — Tester
- Récupérez l'Ingress : `kubectl get ingress`
- Résolvez l'hôte vers l'adresse IP du Ingress controller et testez avec curl :

```bash
curl -H "Host: training.example.com" http://<ingress_controller_ip>/
```

## Questions
- Quelle est la différence entre un Service (NodePort) et un Ingress ?
- Que configure `ingressClassName` ?
