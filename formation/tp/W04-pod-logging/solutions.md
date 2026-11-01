# W04 : Pod Logging — Solutions

## Tâche 1
```bash
kubectl run log-generator --image=busybox --restart=Never \
  -- sh -c 'while true; do echo "$(date) INFO: log generator alive"; sleep 1; done'

kubectl logs -f log-generator
```

## Tâche 2
```bash
kubectl top pod
kubectl top nodes
```

## Tâche 3
- `kubectl logs` affiche la **sortie standard/stderr** des processus du conteneur (logs applicatifs) ; `kubectl top` affiche la **consommation CPU et mémoire en temps réel** des Pods/nœuds, collectée par le metrics-server.
- `kubectl logs <pod> --previous` récupère les logs de l'instance précédente du conteneur (utile après un redémarrage/plantage du conteneur). ⚠️ Sur certains runtimes/plateformes (constaté sur EKS et k3s, containerd), le kubelet ne restitue pas le log du conteneur précédent : `--previous` échoue avec « unable to retrieve container logs ». Le comportement décrit reste conforme à la doc kubectl.
