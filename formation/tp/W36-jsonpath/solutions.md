# W36: JSONPath — Solutions

## Tâche 0
```bash
kubectl get deployment app1 -n test-backup -o json
```

## Tâche 1
```bash
kubectl get pods -n test-backup -o jsonpath='{.items[0].metadata.name}'
```

## Tâche 2
```bash
kubectl get pods -n test-backup -o jsonpath='{.items[*].metadata.name}'
# liste séparée par des espaces de tous les noms de pods
```

## Tâche 3
```bash
# Toutes les images de conteneurs du namespace
kubectl get pods -n test-backup -o jsonpath='{range .items[*]}{.spec.containers[*].image}{"\n"}{end}'

# Noms et versions des nodes, triés
kubectl get nodes -o custom-columns=NAME:.metadata.name,VERSION:.status.nodeInfo.kubeletVersion --sort-by=.metadata.name
# ou en jsonpath pur :
kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.nodeInfo.kubeletVersion}{"\n"}{end}'
# (attention : jsonpath ne trie pas — l'ordre affiché suit celui de l'API ; le tri n'est garanti que par --sort-by)
```
Opérateurs JSONPath utiles : `[*]` (tous les éléments), `[0]` (le premier), `range...end` (itération avec mise en forme), `{"\n"}` (séparateur).
