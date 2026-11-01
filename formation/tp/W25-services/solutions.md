# W25 : Services — Solutions

## Tâche 1
```bash
kubectl run web-server --image=nginx --restart=Never --labels=app=web
```

## Tâche 2
Impérative :
```bash
kubectl expose pod web-server --name=web-service --port=80 --target-port=80 --type=NodePort
```
Déclarative :
```yaml
apiVersion: v1
kind: Service
metadata:
  name: web-service
spec:
  type: NodePort
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080   # doit rester dans la plage --service-node-port-range (30000-32767 par défaut)
```
```bash
kubectl apply -f web-service.yaml
```

## Tâche 3
```bash
kubectl get service web-service   # colonne CLUSTER-IP
curl http://<cluster-ip>          # page d'accueil de nginx
```

## Tâche 4
```bash
kubectl run curlpod --image=curlimages/curl --restart=Never -it -- sh
curl http://<cluster-ip>
curl http://web-service.default.svc.cluster.local   # adaptez « default » à votre namespace (web-service.<ns>.svc.cluster.local)
```

## Tâche 5
- `ClusterIP` : IP virtuelle joignable **uniquement à l'intérieur du cluster** (type par défaut). `NodePort` : ouvre le même port (30000-32767) sur **chaque node**. `LoadBalancer` : provisionne un load balancer externe du cloud provider par-dessus le NodePort.
- Le Service utilise un **selector** (des labels, ici `app=web`) pour trouver ses endpoints ; kube-proxy programme les règles de routage. Endpoints = pods correspondant au selector et Ready.
