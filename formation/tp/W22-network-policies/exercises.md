# W22 : NetworkPolicies — Exercices

## Étape 1 — Refuser tout le trafic vers une application
1. Créez une application `test` à partir d'un Deployment avec l'image `nginx`.
2. Créez un pod `client` (image `busybox` — l'image `nginx` ne contient ni `wget` ni `ping`, elle embarque `curl`).
3. Créez un Service `test` (port 80) exposant les pods `test`.
4. Créez une **NetworkPolicy** qui refuse tout le trafic entrant vers l'application `test`.

```bash
kubectl exec -it client -- sh
wget -O- test
```
La requête doit échouer : le trafic est refusé (le mode d'échec dépend du CNI — connection refused immédiat avec le CNI de k3s/kube-router, timeout avec Calico/Cilium).

## Étape 2 — Limiter l'accès par label
1. Créez un pod nommé `apiserver` avec l'image `nginx` et les labels `app=bookstore,role=api`.
2. Créez une NetworkPolicy qui autorise l'accès à `apiserver` **uniquement** depuis les pods portant le label `app=bookstore`.
3. Testez en créant un pod **avec** le label `app=bookstore` (la requête réussit) et un autre **sans** ce label (la requête échoue).
   Attention : `apiserver` est un pod sans Service — il n'a donc **pas** d'entrée DNS (`wget http://apiserver` donnerait une erreur de résolution indépendante de la policy). Testez par son IP : `kubectl get pod apiserver -o wide`, puis `kubectl exec <client> -- wget -qO- <IP-du-pod-apiserver>`.

## Étape 3 — Autoriser le trafic depuis un namespace
1. Créez une application nommée `web` à partir de l'image `nginx` et exposez-la :

```bash
kubectl run web --namespace=default --image=nginx --labels="app=web" --expose --port=80
```

2. Créez un nouveau namespace `dragon`, puis un pod `dragon` à l'intérieur (utilisez une image fournissant `curl`, ex. `curlimages/curl`), et tentez de joindre le pod `web` :
```bash
kubectl exec -it dragon --namespace=dragon -- curl http://web.default.svc.cluster.local:80
```

3. Créez une NetworkPolicy qui autorise l'accès au pod `web` **uniquement depuis les pods du namespace `default`**, puis refaites le curl depuis le namespace `dragon` — il doit échouer.

## Questions
- Quelle capacité d'un plugin CNI est nécessaire pour que les NetworkPolicies soient appliquées ?
- Un pod sans NetworkPolicy correspondante accepte-t-il ou rejette-t-il le trafic ?
