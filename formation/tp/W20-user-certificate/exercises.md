# W20 : Émettre un certificat pour un utilisateur — Exercices

Référence : https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/#normal-user

## Tâche 1 — Générer une clé privée et une CSR
Créez une clé privée pour un utilisateur nommé `devops` et générez une demande de signature de certificat (CSR) :

```bash
openssl genrsa -out devops.key 2048
openssl req -new -key devops.key -out devops.csr -subj "/CN=devops/O=devops"
```

## Tâche 2 — Créer un CertificateSigningRequest dans Kubernetes
Encodez la CSR en base64 et créez un objet `CertificateSigningRequest` :

- nom : `devops-csr`
- signerName : `kubernetes.io/kube-apiserver-client`
- usages : `client auth`

```bash
cat devops.csr | base64 | tr -d "\n"
```

## Tâche 3 — Approuver et récupérer le certificat
- Listez et approuvez la CSR : `kubectl certificate approve devops-csr`
- Extrayez le certificat émis depuis le statut de la CSR et sauvegardez-le dans `devops.crt`.
- Vérifiez-le : `openssl x509 -in devops.crt -text -noout`

## Tâche 4 — Questions
- Quel est le rôle de l'API CSR (`certificates.k8s.io/v1`) ?
- Que fait l'approbation d'une CSR ? Qui peut la signer ?
