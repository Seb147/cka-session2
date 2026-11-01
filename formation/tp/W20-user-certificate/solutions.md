# W20 : Émettre un certificat pour un utilisateur — Solutions

## Tâche 1
```bash
openssl genrsa -out devops.key 2048
openssl req -new -key devops.key -out devops.csr -subj "/CN=devops/O=devops"
```

## Tâche 2
```bash
CSR=$(cat devops.csr | base64 | tr -d "\n")
cat <<EOF > devops-csr.yaml
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: devops-csr
spec:
  request: ${CSR}
  signerName: kubernetes.io/kube-apiserver-client
  usages:
  - client auth
EOF
kubectl apply -f devops-csr.yaml
```

## Tâche 3
```bash
kubectl get csr
kubectl certificate approve devops-csr
kubectl get csr devops-csr -o jsonpath='{.status.certificate}' | base64 -d > devops.crt

openssl x509 -in devops.crt -text -noout
# Subject: CN = devops, O = devops
```
> Sur un cluster **EKS** (vérifié) : la CSR est bien créée et `kubectl certificate approve` fonctionne, mais le certificat n'est **jamais émis** — le plan de contrôle géré n'exécute pas le contrôleur de signature CSR. `.status.certificate` reste vide. Ce TP nécessite un cluster kubeadm (ou un signer externe type cert-manager).
## Tâche 4
- L'API CSR permet à des clients externes de demander des certificats X.509 via le cluster lui-même, en suivant le cycle de vie demande → approbation/refus → émission.
- L'approbation marque la CSR comme approuvée ; le **kube-controller-manager** (signer `kubernetes.io/kube-apiserver-client`, adossé à la CA du cluster) la signe ensuite et stocke le certificat émis dans `.status.certificate`.
