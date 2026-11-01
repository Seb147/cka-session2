# W08 : ConfigMaps & Secrets — Solutions

## Tâche 1
```bash
kubectl create configmap single-value-config --from-literal=app_name=MyApp --from-literal=version=1.0.0
```
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: mypod
spec:
  restartPolicy: Never
  containers:
  - name: mycontainer
    image: busybox
    command: ["sh", "-c", "echo $APP_NAME"]
    env:
    - name: APP_NAME
      valueFrom:
        configMapKeyRef:
          name: single-value-config
          key: app_name
```
```bash
kubectl logs pod/mypod mycontainer   # Résultat : MyApp
```

## Tâche 2
```bash
kubectl create configmap full-config \
  --from-literal=database_url=http://database.example.com \
  --from-literal=api_endpoint=http://api.example.com/v1 \
  --from-literal=retry_times=5
```
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: full-config-pod
spec:
  containers:
  - name: busy
    image: busybox
    command: ["sleep", "3600"]
    envFrom:
    - configMapRef:
        name: full-config
```
```bash
kubectl exec -it full-config-pod -- /bin/sh
env   # database_url, api_endpoint et retry_times sont tous présents
```

## Tâche 3
```bash
kubectl create secret generic db-secret --from-literal=db-user=admin --from-literal=db-pass=s3cr3t
```
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: secret-pod
spec:
  containers:
  - name: busy
    image: busybox
    command: ["sleep", "3600"]
    env:
    - name: DB_USER
      valueFrom:
        secretKeyRef:
          name: db-secret
          key: db-user
    - name: DB_PASS
      valueFrom:
        secretKeyRef:
          name: db-secret
          key: db-pass
```
```bash
kubectl exec -it secret-pod -- /bin/sh
env | grep DB_    # affiche DB_USER=admin et DB_PASS=s3cr3t
```
Remarque : les données d'un Secret sont encodées en base64 (`echo s3cr3t | base64` = `czNjcjN0`), et non chiffrées.
