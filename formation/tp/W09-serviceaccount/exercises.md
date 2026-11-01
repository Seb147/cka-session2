# W09 : ServiceAccount — Exercices

## Tâche 1 — Créer un ServiceAccount
Créez un nouveau ServiceAccount nommé `mon-serviceaccount`.
Vérifiez qu'il a été créé correctement en listant tous les ServiceAccounts du cluster/namespace.

## Tâche 2 — Role et RoleBinding
Créez un Role ayant la permission de **lister les Pods** dans le namespace `default`.
Liez ce Role au ServiceAccount créé dans la tâche 1 à l'aide d'un RoleBinding.

## Tâche 3 — Utiliser le ServiceAccount dans un Pod
Créez un nouveau Pod qui utilise `mon-serviceaccount`.
Assurez-vous que le Pod fonctionne correctement et que le ServiceAccount est correctement attaché (vérifiez la spec du Pod).

## Tâche 4 — Désactiver le montage automatique du token
Modifiez la configuration du Pod pour désactiver le montage automatique du token du ServiceAccount à l'aide de `automountServiceAccountToken: false`.
Vérifiez que le token du ServiceAccount par défaut n'est **pas** monté à l'intérieur du Pod :

```bash
kubectl exec -it <pod> -- ls /var/run/secrets/kubernetes.io/serviceaccount
```

## Tâche 5 — Questions
- Quel est le rôle d'un ServiceAccount dans Kubernetes ?
- En quoi un ServiceAccount est-il différent d'un utilisateur classique ?
- Pourquoi pourrait-on vouloir désactiver le ServiceAccount par défaut dans un Pod ?
