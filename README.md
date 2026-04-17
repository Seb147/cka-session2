# CKA - Préparation à la certification Certified Kubernetes Administration

Bienvenue ! Ce projet contient tout ce qu'il faut pour animer votre formation.

## 📋 Table des matières

- [C'est quoi ce projet ?](#cest-quoi-ce-projet-)
- [Comment ça marche ?](#comment-ça-marche-)
- [Mettre ma formation en ligne](#mettre-ma-formation-en-ligne)
- [Créer mes slides](#créer-mes-slides)
- [Enregistrer et envoyer mes modifications sur GitLab](#enregistrer-et-envoyer-mes-modifications-sur-gitlab)
- [Développement en Local (Optionnel)](#développement-en-local-optionnel)
- [Personnaliser l'environnement](#personnaliser-lenvironnement)
- [Gestion Automatique des Dépendances](#gestion-automatique-des-dépendances)
- [Partager mes slides ou les exporter en PDF](#partager-mes-slides-ou-les-exporter-en-pdf)
- [Aide et support](#aide-et-support)

## 🎯 C'est quoi ce projet ?

Ce projet crée automatiquement un site web pour votre formation. Les participants pourront :

| Ce qu'ils peuvent faire                                | Où le trouver sur le site |
| ------------------------------------------------------ | ------------------------- |
| **Voir vos slides** (comme PowerPoint)                 | `/slides/`                |
| **Écrire du code** dans leur navigateur                | `/code/`                  |
| **Dessiner** sur un tableau blanc virtuel              | `/whiteboard/`            |
| **Accéder à tout ça** depuis une page d'accueil simple | `/` (page principale)     |

**En gros :** Tout ce dont vous avez besoin pour votre formation est sur un seul site web !

## 🏗️ Type de formation


### Formation Kubernetes 🎯

Votre formation utilise **Kubernetes (AWS EKS)** avec :
- **Cluster Kubernetes managé** avec plusieurs serveurs (nodes)
- **Namespace personnel** pour chaque participant
- **Outils pré-installés** : kubectl, helm, k9s, AWS CLI, kustomize
- **Infrastructure automatique** : scaling, monitoring, sécurité

**Ce que cela signifie pour vous** : Les participants auront accès à un vrai cluster Kubernetes pour pratiquer des déploiements cloud-native, manipuler des pods, services, ingress, etc.

**Accès participants** :
- Interface web code-server : `/code/`
- Commandes kubectl pré-configurées dans le terminal
- Chaque participant a son namespace Kubernetes isolé



## 🚀 Comment ça marche ?

Pas besoin d'installer quoi que ce soit ! Tout se fait automatiquement sur GitLab.

### Qu'est-ce que GitLab ?

GitLab, c'est comme un coffre-fort magique sur internet qui :
- **Stocke votre projet** (vos slides, exercices, etc.)
- **Met tout en ligne automatiquement** quand vous cliquez sur un bouton
- **Crée le site web de votre formation** sans que vous ayez à faire quoi que ce soit

### Ce dont vous avez besoin (déjà configuré normalement)

Pour que la magie fonctionne, GitLab a besoin de quelques "clés secrètes". C'est comme les codes pour ouvrir un coffre-fort.

| Ce qui est nécessaire      | À quoi ça sert                               |
| -------------------------- | -------------------------------------------- |
| `AWS_ACCESS_KEY_ID`        | Pour créer le site web sur Amazon           |
| `AWS_SECRET_ACCESS_KEY`    | Le mot de passe pour accéder à Amazon       |
| `GITLAB_TOKEN`             | Pour que GitLab puisse enregistrer des infos |

| `AWS_EKS_CLUSTER_NAME`     | Nom du cluster Kubernetes (auto-généré)      |
| `KUBECONFIG`               | Configuration kubectl (auto-générée)         |


**Note :** Normalement, tout ça est déjà configuré par votre équipe IT. Si ça ne marche pas, demandez de l'aide à votre responsable.

## 📁 Ce que contient ce projet

Voici les dossiers les plus importants pour vous :

```
votre-formation/
├── README.md              ← Vous êtes ici !
├── formation/
│   ├── slides/            ← Vos slides de présentation
│   └── tp/                ← Vos exercices pratiques
└── ci/                    ← Fichiers techniques (ne touchez pas si vous ne savez pas)
```

**Ce qui vous intéresse :**
- **formation/slides/** : Modifiez vos slides ici
- **formation/tp/** : Ajoutez vos exercices ici

**Les autres dossiers** : Ce sont des fichiers techniques qui font marcher la magie automatique. Vous n'avez pas besoin d'y toucher !

### À quoi sert le dossier formation/tp/ ?

Le dossier **`formation/tp/`** est l'endroit où vous mettez les **exercices pratiques** (travaux pratiques) pour vos participants.

**Exemples d'utilisation :**

```
formation/tp/
├── exercice-1/
│   ├── README.md          ← Instructions de l'exercice
│   ├── starter-code.py    ← Code de départ
│   └── solution.py        ← Solution (optionnelle)
├── exercice-2/
│   ├── README.md
│   └── template.js
└── projet-final/
    ├── README.md
    ├── requirements.txt
    └── data/
```

**Ce qui se passe avec ce dossier :**

1. **Vous créez vos exercices** dans ce dossier sur votre ordinateur
2. **Vous les envoyez sur GitLab** (commit + push)
3. **Le pipeline les déploie** automatiquement sur le serveur
4. **Les participants y accèdent** via l'éditeur de code en ligne à `/code/`

**Les participants verront** : Tous les fichiers et dossiers que vous mettez dans `formation/tp/` apparaîtront dans leur workspace VS Code en ligne. Ils pourront les modifier, exécuter le code, et travailler dessus directement dans leur navigateur.

**Bonnes pratiques :**
- Créez un dossier par exercice
- Ajoutez toujours un README.md avec les instructions
- Incluez des fichiers de départ (templates) si nécessaire
- Vous pouvez mettre des solutions dans un sous-dossier `solutions/`
- Organisez comme bon vous semble - c'est votre espace !

**Actuellement** : Le dossier est vide (juste un fichier `.gitkeep`). À vous de le remplir !

## 🌐 Mettre ma formation en ligne

### Étape par étape (super simple !)

**1. Allez sur le site GitLab**

Ouvrez votre navigateur et allez sur le site GitLab de Neosoft (demandez l'URL à un collègue si vous ne l'avez pas).

**2. Trouvez votre projet**

Cherchez le nom de votre formation dans la liste de vos projets.

**3. Cliquez sur "Build" dans le menu de gauche**

Puis cliquez sur "Pipelines" (c'est comme ça qu'on appelle le système automatique).

**4. Cliquez sur le gros bouton bleu "Run Pipeline"**

**5. (Optionnel) Changez des paramètres si vous voulez**

Vous pouvez modifier ces choses avant de lancer :

| Paramètre            | Ce que ça change                                        | Valeur par défaut       |
| -------------------- | ------------------------------------------------------- | ----------------------- |
| `TRAINER_NAME`       | Votre nom qui apparaît sur les slides                   | Votre nom GitLab        |
| `TRAINER_EMAIL`      | Votre email                                             | Votre email GitLab      |
| `PARTICIPANTS`       | Les noms des participants (séparés par des virgules)    | Juste vous              |
| `AUTO_STOP_IN`       | Combien de temps le site reste en ligne (ex: `4 days`) | 4 jours                 |

**6. Cliquez encore sur "Run Pipeline" pour lancer**

**7. Attendez un peu (5-10 minutes)**

Le système crée votre site web. Vous pouvez voir la progression sur GitLab.

**8. Récupérez l'adresse de votre site**

Une fois terminé, votre site sera accessible à une adresse comme :
```
https://ma-formation.formations.neosoft-training.fr
```

Vous trouverez l'adresse exacte dans GitLab, dans la section "Environments" (Environnements).

### Comment accéder à mon site ?

**L'adresse :** Vous la trouvez dans GitLab → Build → Environments

**Les mots de passe :** Ils sont générés automatiquement. Vous les trouvez :
1. Allez dans GitLab → Build → Pipelines
2. Cliquez sur le dernier pipeline qui a réussi (avec une coche verte ✅)
3. Cherchez le job appelé `deploy:ansible`
4. Téléchargez les "artifacts" (fichiers générés)
5. Les mots de passe sont dedans !


### Accès au cluster Kubernetes

Les participants accèdent au cluster Kubernetes via :

1. **L'éditeur de code en ligne** (`/code/`) avec kubectl pré-configuré
2. **Chaque participant a son namespace** : `participant-{nom}`
3. **Commandes kubectl disponibles** immédiatement dans le terminal

**Pour tester le cluster** :
```bash
# Dans le terminal de code-server
kubectl get nodes
kubectl get namespaces
kubectl get pods -n participant-votreprenom
```

**Credentials partagés** : Tous les participants utilisent le même utilisateur IAM avec accès au cluster. L'isolation se fait via les namespaces Kubernetes.


### Éteindre mon site

Votre site s'éteint automatiquement après quelques jours (pour ne pas gaspiller de ressources).

**Pour l'éteindre manuellement :**
1. GitLab → Build → Environments
2. Cliquez sur le bouton "Stop" à côté de votre environnement

## 🎨 Créer mes slides

Les slides, ce sont vos diapositives de présentation (comme PowerPoint, mais en mieux !).

### Où sont mes slides ?

Ils sont dans le dossier **`formation/slides/`**

### Comment les modifier ?

**1. Ouvrez le fichier `slides.md`**

C'est un fichier texte simple. Vous pouvez l'ouvrir avec n'importe quel éditeur de texte.

<details>
<summary><b>Sur Windows</b></summary>

**Méthode facile :**
1. Ouvrez l'Explorateur Windows
2. Naviguez jusqu'au dossier de votre projet
3. Allez dans `formation` → `slides`
4. Faites un clic droit sur `slides.md`
5. Choisissez "Ouvrir avec" → "Bloc-notes" (ou Visual Studio Code si vous l'avez)

**Avec Visual Studio Code (recommandé) :**
1. Téléchargez VS Code : https://code.visualstudio.com/
2. Installez-le
3. Faites un clic droit sur le dossier de votre projet
4. Choisissez "Ouvrir avec Code"
5. Dans VS Code, allez dans `formation/slides/slides.md`

**Depuis PowerShell :**
```powershell
# Avec le Bloc-notes
notepad formation\slides\slides.md

# Ou avec VS Code (si installé)
code formation\slides\slides.md
```
</details>

<details>
<summary><b>Sur WSL, Mac, ou Linux</b></summary>

**Depuis le terminal :**
```bash
# Avec nano (simple)
nano formation/slides/slides.md

# Avec VS Code (si installé)
code formation/slides/slides.md

# Ou ouvrez le dossier dans votre éditeur de fichiers
```
</details>

**2. Écrivez votre contenu**

C'est du Markdown (un format simple pour écrire du texte). Voici un exemple :

```markdown
---
layout: cover
---

# Bienvenue à ma formation

Ma super formation Python

---

# Mon premier slide

Voici ce que vous allez apprendre :
- Point 1
- Point 2
- Point 3

---

# Un autre slide

Vous pouvez aussi ajouter du code :

​```python
print("Hello World!")
​```
```

**3. Pour séparer les slides, utilisez `---`**

Chaque fois que vous écrivez `---`, ça crée un nouveau slide.

**4. Ajoutez des images**

Mettez vos images dans `formation/slides/images/` et utilisez-les comme ça :

```markdown
![Description de l'image](images/mon-image.png)
```

### Voir mes slides avant de les mettre en ligne

Vous avez deux options pour prévisualiser vos slides :

#### Option 1 : Utiliser GitLab (recommandé pour débutants)

1. Modifiez votre `slides.md`
2. Envoyez sur GitLab (commit + push)
3. Lancez le pipeline
4. Regardez le résultat en ligne

**Avantages** : Simple, pas d'installation, fonctionne partout

#### Option 2 : Tester en local (pour utilisateurs avancés)

Si vous avez configuré l'environnement de développement local (voir section "Développement en Local"), vous pouvez :

```bash
# Assurez-vous d'être en mode développement
export MISE_ENV=development

# Lancez le serveur de slides
mise run slides:show
```

Vos slides s'ouvriront automatiquement et se rechargeront à chaque modification !

**Avantages** : Rechargement instantané, pas besoin d'attendre le pipeline

**Prérequis** : Environnement de développement configuré (voir section dédiée ci-dessous)

**Conseil Windows** : Le plus simple est d'utiliser GitLab directement, ou configurez WSL pour le développement local.

### Des exemples ?

Regardez le fichier `slides.example.md` dans le dossier `formation/slides/`. Il montre plein d'exemples de ce que vous pouvez faire !

## 💾 Enregistrer et envoyer mes modifications sur GitLab

Une fois que vous avez modifié vos slides ou vos exercices, il faut les envoyer sur GitLab pour que le système automatique les mette en ligne.

### Méthode 1 : Avec Visual Studio Code (le plus simple pour débutants)

**1. Ouvrez votre projet dans VS Code**
- Faites un clic droit sur le dossier → "Ouvrir avec Code"

**2. Faites vos modifications**
- Éditez vos fichiers (slides, exercices, etc.)

**3. Enregistrez vos modifications**
- `Ctrl + S` (Windows) ou `Cmd + S` (Mac)

**4. Regardez l'icône de contrôle de source**
- Cliquez sur l'icône avec des branches dans la barre de gauche (ou appuyez sur `Ctrl + Shift + G`)
- Vous verrez vos fichiers modifiés

**5. Créez un "commit"**
- Tapez un message qui décrit vos changements (ex: "Ajout des slides de la section 2")
- Cliquez sur le bouton "✓ Commit"

**6. Envoyez sur GitLab**
- Cliquez sur "⬆ Sync Changes" ou "Push"
- Vos modifications sont maintenant sur GitLab !

### Méthode 2 : Avec le terminal (pour utilisateurs avancés)

<details>
<summary><b>Sur Windows PowerShell</b></summary>

```powershell
# 1. Voir ce qui a changé
git status

# 2. Ajouter tous les fichiers modifiés
git add .

# 3. Créer un commit avec un message
git commit -m "Ajout des slides de la section 2"

# 4. Envoyer sur GitLab
git push
```
</details>

<details>
<summary><b>Sur WSL, Mac, ou Linux</b></summary>

```bash
# 1. Voir ce qui a changé
git status

# 2. Ajouter tous les fichiers modifiés
git add .

# 3. Créer un commit avec un message
git commit -m "Ajout des slides de la section 2"

# 4. Envoyer sur GitLab
git push
```
</details>

### Après avoir envoyé mes modifications

Une fois que vos modifications sont sur GitLab :
1. Retournez sur le site GitLab
2. Relancez le pipeline (Build → Pipelines → Run Pipeline)
3. Attendez quelques minutes
4. Vos nouvelles slides apparaissent sur votre site !

**Note :** Vous n'avez pas besoin de relancer le pipeline à chaque modification. Vous pouvez faire plusieurs modifications, les envoyer sur GitLab, et lancer le pipeline une seule fois à la fin.

## 💻 Développement en Local (Optionnel)

### Introduction : Deux façons de travailler

Ce projet peut fonctionner de deux manières différentes :

| Mode | Où ça tourne | Quand l'utiliser | Besoin d'installer des outils |
|------|-------------|------------------|-------------------------------|
| **En ligne (Production)** | Sur GitLab + AWS | Pour déployer votre formation réelle | ❌ Non |
| **En local (Développement)** | Sur votre ordinateur | Pour tester avant de déployer | ✅ Oui |

**Pour la plupart des formateurs** : Utilisez le mode en ligne ! C'est plus simple.

**Mode local** : Utile si vous voulez tester vos slides avant déploiement ou comprendre le système.

### La variable magique : MISE_ENV

Le projet utilise une variable d'environnement appelée `MISE_ENV` pour savoir dans quel mode fonctionner :

- `MISE_ENV=production` → Mode en ligne (utilisé automatiquement par GitLab, ligne 71 de .gitlab-ci.yml)
- `MISE_ENV=development` → Mode local (pour votre ordinateur)

**Sur GitLab** : Configuré automatiquement à `production`
**Sur votre ordinateur** : Vous devez le définir vous-même

### Prérequis pour le développement local

**Sur Mac, Linux, ou WSL :**

1. **Installez mise** (gestionnaire d'outils)
   ```bash
   curl https://mise.run | sh
   ```

2. **Activez mise dans votre shell**
   ```bash
   # Pour bash
   echo 'eval "$(mise activate bash)"' >> ~/.bashrc

   # Pour zsh
   echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
   ```

3. **Redémarrez votre terminal**

4. **Définissez MISE_ENV en développement**
   ```bash
   export MISE_ENV=development
   ```

5. **Allez dans le dossier du projet et installez tout**
   ```bash
   cd /chemin/vers/votre-formation
   mise install
   ```

   Cette commande installe automatiquement :
   - Node.js 24 (pour les slides)
   - Python 3.14 (pour Ansible)
   - pre-commit (pour les hooks de qualité)
   - Tous les autres outils nécessaires

**Note Windows** : Le mode développement local est compliqué sur Windows natif. Utilisez WSL ou travaillez directement avec GitLab.

### Tester vos slides en local

Une fois mise installé avec `MISE_ENV=development` :

```bash
# Construire les slides depuis le template
mise run slides:build

# Lancer Slidev en mode développement (ouvre un navigateur)
mise run slides:show

# Exporter en PDF
mise run slides:export
```

**Astuce** : Avec `mise run slides:show`, vos slides se rechargent automatiquement à chaque modification !

### Tester l'environnement complet en local avec Docker

Vous pouvez tester l'environnement complet (code-server, whiteboard, etc.) en local :

```bash
# Déployer la stack complète localement
mise run local:deploy

# Démarrer les services Docker
mise run local:up

# Voir les logs
mise run local:logs

# Redémarrer les services
mise run local:restart

# Arrêter les services
mise run local:down

# Nettoyer les fichiers générés
mise run local:clean
```

Les services seront accessibles sur localhost (les ports seront indiqués dans les logs).

### Comprendre les fichiers de configuration mise

Le projet utilise plusieurs fichiers mise selon le mode :

| Fichier | Quand il est utilisé | Ce qu'il contient |
|---------|---------------------|-------------------|
| `mise.toml` | Toujours | Configuration de base + tâches de production |
| `mise.development.toml` | Quand `MISE_ENV=development` | Outils de dev (Node, Python, pre-commit) + tâches locales |
| `mise.production.toml` | Quand `MISE_ENV=production` | Surcharges pour le CI (formats de sortie) |

**Important** : mise charge automatiquement le bon fichier selon `MISE_ENV` !

### Hooks pre-commit : qualité de code automatique

Le projet utilise des **hooks pre-commit** pour vérifier automatiquement votre code avant chaque commit Git.

**Installation automatique** : Quand vous êtes en mode développement et entrez dans le dossier du projet, mise lance automatiquement `pre-commit install`.

**Ce que font les hooks** :
- Supprime les espaces en fin de ligne
- Vérifie la syntaxe YAML
- Formate le code Terraform
- Lance tflint (linter Terraform)
- Lance tfsec (sécurité Terraform)
- Lance ansible-lint (linter Ansible)
- Valide la configuration Renovate

**Si un hook échoue** : Corrigez les erreurs, puis recommitez.

**Désactiver temporairement** (déconseillé) :
```bash
git commit --no-verify -m "Message"
```

### Workflow recommandé pour le développement local

1. **Configurez votre environnement une fois**
   ```bash
   export MISE_ENV=development
   cd votre-formation/
   mise install
   ```

2. **Modifiez vos slides**
   ```bash
   # Ouvrez l'éditeur
   code formation/slides/slides.md

   # Lancez le serveur de développement
   mise run slides:show
   ```

3. **Testez en temps réel**
   - Vos slides se rechargent automatiquement dans le navigateur

4. **Commitez vos changements**
   ```bash
   git add .
   git commit -m "Amélioration des slides section 2"
   # Les hooks pre-commit vérifient automatiquement
   git push
   ```

5. **Déployez sur GitLab quand vous êtes satisfait**
   - Lancez le pipeline
   - Votre formation est en ligne !

### Différences entre développement et production

| Aspect | Développement (local) | Production (GitLab/AWS) |
|--------|----------------------|------------------------|
| MISE_ENV | `development` | `production` |
| Outils installés | Node, Python, pre-commit, etc. | Uniquement outils de prod (Terraform, Ansible) |
| Tâches disponibles | Toutes (slides:show, local:up, etc.) | Uniquement tâches de déploiement |
| Hooks pre-commit | ✅ Actifs | ❌ Non utilisés |
| Infrastructure | Docker local | AWS EC2 réel |
| Coût | Gratuit | Coûte des crédits AWS |

## 🛠️ Personnaliser l'environnement

### Ajouter des outils pour les participants

Si vous voulez que les participants aient accès à certains outils (Python, Node.js, etc.), vous pouvez les ajouter.

**Créez ce fichier :** `ci/ansible/group_vars/workstation/mise.yml`

**Et mettez dedans :**

```yaml
code_server_extra_mise_tools:
  - name: python
    version: "3.12"
  - name: node
    version: "22"
```


**Note** : En mode Kubernetes, plusieurs outils sont déjà installés automatiquement :
- `kubectl`, `helm`, `k9s`, `kubectx`, `kubie`, `kustomize`, `helmfile`
- AWS CLI avec credentials pré-configurés
- Vous pouvez en ajouter d'autres avec la même méthode.


### Ajouter des extensions à l'éditeur de code

L'éditeur de code en ligne, c'est comme Visual Studio Code. Vous pouvez y ajouter des extensions.

**Créez ce fichier :** `ci/ansible/group_vars/workstation/code-server.yml`

**Et mettez dedans :**

```yaml
code_server_extra_extensions:
  - ms-python.python          # Pour Python
  - golang.go                 # Pour Go
  - hashicorp.terraform       # Pour Terraform
```

**Note :** Pour trouver le nom d'une extension, allez sur le [marketplace de VS Code](https://marketplace.visualstudio.com/vscode) et cherchez-la. Le nom est dans l'URL.

### Extensions déjà installées

Votre environnement a déjà ces extensions pratiques :
- Pack de langue française
- Coloration des commentaires
- Support YAML
- Et d'autres outils utiles !

### ⚡ Ajouter des scripts de démarrage personnalisés

Vous pouvez ajouter des scripts qui seront exécutés automatiquement au démarrage de votre environnement de formation (avant l'ouverture du VS Code en ligne, etc.).

#### Comment ça marche ?

- Placez vos scripts shell (`.sh`) dans le dossier prévu à cet effet (voir documentation technique ou demandez à votre responsable).
- Les scripts sont exécutés **dans l'ordre alphabétique** (ex: `01-setup.sh`, `02-install.sh`, etc.).
- Cela permet de préparer l'environnement, installer des outils, configurer des variables, etc.

#### Utiliser les outils installés avec mise

Si votre script doit utiliser un outil installé via `mise` (par exemple : `terraform`, `aws`, `node`, etc.), **vous devez préfixer la commande** par :

```bash
~/.local/bin/mise x -- <votre_commande>
```

**Exemple :**
```bash
~/.local/bin/mise x -- terraform version
~/.local/bin/mise x -- aws s3 ls
```

Cela garantit que la bonne version de l'outil (gérée par mise) est utilisée dans le script de démarrage.

**Astuce :**
- Utilisez des noms de scripts avec un préfixe numérique pour contrôler l'ordre d'exécution.
- Rendez vos scripts exécutables (`chmod +x mon-script.sh`).


## 🔄 Gestion Automatique des Dépendances

Ce projet utilise **Renovate** pour garder automatiquement toutes les dépendances à jour.

### C'est quoi Renovate ?

Renovate est un robot qui :
- **Surveille** les nouvelles versions de tous vos outils (Terraform, Ansible, Docker, Python, etc.)
- **Crée automatiquement** des merge requests (MR) sur GitLab quand une mise à jour est disponible
- **Vous alerte** quand quelque chose doit être mis à jour
- **Groupe** les mises à jour par catégorie (docker, terraform, ansible)

### Configuration

La configuration se trouve dans `renovate.json` à la racine du projet.

**Ce qui est surveillé automatiquement :**
- Images Docker (dans .gitlab-ci.yml)
- Modules Terraform
- Rôles Ansible
- Dépendances Python (pyproject.toml)
- Outils mise (mise.toml)
- Et bien plus !

**Paramètres configurés :**
- Merge automatique des mises à jour majeures
- Dashboard des dépendances activé
- Groupement par type (docker, terraform, ansible)
- Assignation automatique des MR

### Comment ça marche en pratique

1. **Renovate scanne votre projet** régulièrement
2. **Une nouvelle version est détectée** (par exemple : Terraform 1.11.4 → 1.11.5)
3. **Une merge request est créée** automatiquement sur GitLab
4. **Les tests CI passent** (ou pas)
5. **Vous reviewez et mergez** (ou Renovate merge automatiquement selon la config)

### Tester Renovate en local

Vous pouvez tester Renovate localement avec le script `renovate.sh` :

```bash
# Lance Renovate dans un conteneur Gitea local
./renovate.sh
```

**Ce que fait ce script :**
1. Démarre un serveur Gitea temporaire (comme GitLab mais en local)
2. Pousse votre code dessus
3. Lance Renovate contre ce serveur
4. Affiche les mises à jour disponibles
5. Crée des pull requests de test

**Prérequis** : Docker, jq, git

**Résultats** : Les résultats sont stockés dans le dossier `tmp/` :
- `renovate-log.json` : Logs complets
- `renovate-dependencies.json` : Liste de toutes les dépendances
- `renovate-dependencies-updates.json` : Dépendances avec mises à jour
- `renovate-errors.json` : Erreurs rencontrées

### Désactiver Renovate

Si vous voulez désactiver Renovate :
1. Supprimez le fichier `renovate.json`
2. Ou commentez le hook dans `.pre-commit-config.yaml`

**Note** : C'est déconseillé ! Renovate vous aide à rester à jour sans effort.

### Dépendances Python

Le projet utilise **uv** (gestionnaire de paquets Python ultra-rapide) et définit ses dépendances dans `pyproject.toml` :

```toml
[project]
dependencies = [
    "ansible-core>=2.20.0",
    "ansible-lint>=25.12.0"
]
```

**Installation automatique** : Quand vous lancez `mise run ansible:deploy`, uv synchronise automatiquement les dépendances avec `uv sync`.

**En local** : Avec `MISE_ENV=development`, les hooks mise exécutent `uv sync --active` automatiquement à l'entrée du projet.

**Vous n'avez rien à faire** : Tout est géré automatiquement par mise + uv !

## 📤 Partager mes slides ou les exporter en PDF

### Option 1 : Partager le lien web (le plus simple)

Quand votre formation est en ligne, les participants peuvent voir les slides directement à :
```
https://votre-formation.labneosoft.fr/slides/
```

C'est interactif et ils peuvent naviguer dedans !

### Option 2 : Exporter en PDF

Si vous voulez envoyer un fichier PDF par email :

**Sur votre ordinateur (nécessite des outils) :**
```bash
mise run slides:export
```

**Ou alors :**
Une fois votre formation en ligne, vous pouvez ouvrir les slides dans votre navigateur et utiliser "Imprimer → Enregistrer en PDF".

## ❓ Aide et support

### Questions fréquentes

**Q : Comment je modifie mes slides ?**
R : Éditez le fichier `formation/slides/slides.md` avec n'importe quel éditeur de texte (Bloc-notes, VS Code, etc.).

**Q : Où je mets mes exercices ?**
R : Dans le dossier `formation/tp/`. Créez des fichiers et dossiers comme vous voulez.

**Q : Comment je change le nom ou l'email qui apparaît sur les slides ?**
R : Quand vous lancez le pipeline sur GitLab, vous pouvez modifier les variables `TRAINER_NAME` et `TRAINER_EMAIL`.

**Q : Mon site est éteint, comment je le rallume ?**
R : Retournez sur GitLab et relancez un pipeline (Build → Pipelines → Run Pipeline).

**Q : Je veux garder mon site en ligne plus longtemps**
R : Changez la variable `AUTO_STOP_IN` quand vous lancez le pipeline. Par exemple, mettez `7 days` pour 7 jours.

**Q : Je peux tester en local sur mon ordinateur ?**
R : Oui, mais c'est compliqué et nécessite d'installer plein de choses. Le plus simple est d'utiliser GitLab directement.

**Q : J'utilise Windows, est-ce que ça va marcher ?**
R : Oui ! Vous pouvez éditer vos fichiers avec le Bloc-notes ou VS Code, puis les envoyer sur GitLab. Tout le reste se fait automatiquement en ligne.

**Q : C'est quoi la différence entre PowerShell et WSL ?**
R :
- **PowerShell** : Le terminal natif de Windows. Parfait pour les commandes Git de base.
- **WSL** : Linux dans Windows. Plus puissant mais plus complexe à installer. Pas nécessaire pour juste modifier des slides !

**Q : Les commandes avec `mise run` ne marchent pas sur Windows**
R : C'est normal. Ces commandes sont pour les utilisateurs avancés qui veulent tester en local. Sur Windows, utilisez plutôt GitLab directement !

**Q : C'est quoi MISE_ENV ?**
R : C'est une variable qui indique à mise quel mode utiliser. En production (GitLab), c'est automatiquement `production`. Pour le développement local, définissez `MISE_ENV=development`. Voir la section "Développement en Local".

**Q : Je dois installer des choses pour juste modifier mes slides ?**
R : Non ! Si vous voulez juste modifier les slides et les mettre en ligne, vous n'avez rien à installer. Modifiez `slides.md`, faites un commit, poussez sur GitLab, et lancez le pipeline. L'installation locale est optionnelle.

**Q : Qu'est-ce que je mets dans le dossier formation/tp/ ?**
R : Vos exercices pratiques ! Créez un dossier par exercice avec un README.md et les fichiers de code. Les participants y auront accès via l'éditeur en ligne. Voir la section dédiée.

**Q : C'est quoi ces merge requests automatiques sur GitLab ?**
R : C'est Renovate, un robot qui propose des mises à jour automatiques de vos dépendances. Vous pouvez les accepter ou les ignorer. C'est configuré dans `renovate.json`.

**Q : Les hooks pre-commit m'empêchent de commiter**
R : C'est normal ! Ils vérifient la qualité de votre code. Lisez le message d'erreur et corrigez le problème. Souvent, ils corrigent automatiquement (formatage). Recommitez après correction.

**Q : Quelle est la différence entre mise.toml et mise.development.toml ?**
R : `mise.toml` contient la configuration de base. `mise.development.toml.jinja` est chargé EN PLUS quand `MISE_ENV=development`, ajoutant des outils et tâches pour le développement local.

**Q : Comment les participants accèdent-ils au cluster Kubernetes ?**

R : Via l'éditeur de code en ligne (`/code/`). kubectl est pré-configuré avec les bonnes credentials. Chaque participant a son namespace isolé (`participant-{nom}`).


**Q : Puis-je passer d'une formation simple à Kubernetes ?**
R : Non, le type de formation est défini lors de la création du projet avec Copier. Si vous voulez changer, il faut régénérer le projet avec `copier copy` et choisir l'autre option.


**Q : Comment gérer les quotas et limites des participants ?**
R : Chaque namespace participant peut avoir des ResourceQuotas et LimitRanges configurés dans Terraform (`ci/terraform/eks.tf`). Par défaut, des limites raisonnables sont appliquées.

**Q : Les participants peuvent-ils détruire le cluster ?**
R : Non. Les participants ont des permissions limitées à leur namespace uniquement. Ils ne peuvent pas modifier les ressources système ou accéder aux namespaces des autres.


### En cas de problème

**Le pipeline échoue sur GitLab**
- Regardez les messages d'erreur dans GitLab
- Souvent c'est un problème de configuration AWS ou de permissions
- Contactez votre équipe IT

**Je ne trouve pas l'adresse de mon site**
- GitLab → Build → Environments
- L'URL est affichée là

**Les slides ne s'affichent pas bien**
- Vérifiez qu'il n'y a pas d'erreur de syntaxe dans votre `slides.md`
- Les `---` doivent être sur une ligne seule
- Pas d'espace avant ou après les `---`

**Git push ne marche pas**
- Vérifiez que vous avez configuré Git :
  ```bash
  git config --global user.name "Votre Nom"
  git config --global user.email "votre@email.com"
  ```
- Vérifiez que vous avez accès au projet sur GitLab

**Sur Windows : "'\r' command not found" ou problèmes de fins de ligne**
- Git convertit automatiquement les fins de ligne sur Windows
- C'est normal, ça n'affecte pas votre formation

**Sur Windows : "Permission denied" lors du git push**
- Vous devez peut-être configurer une clé SSH
- Ou utilisez HTTPS et entrez votre nom d'utilisateur/mot de passe GitLab
- Demandez à votre IT de vous aider avec la configuration Git

**Visual Studio Code ne reconnaît pas Git**
- Installez Git for Windows : https://git-scm.com/download/win
- Redémarrez VS Code après l'installation

**Je ne comprends rien**
- C'est normal ! Demandez de l'aide à un collègue ou contactez l'équipe support
- Vous n'avez pas besoin de tout comprendre pour créer une belle formation

**Problèmes de développement local**

**`mise run slides:show` ne fonctionne pas**
- Vérifiez que `MISE_ENV=development` est défini : `echo $MISE_ENV`
- Réinstallez les outils : `mise install`
- Vérifiez Node.js : `mise which node`
- Supprimez node_modules et réessayez : `cd formation/slides && rm -rf node_modules && npm install`

**Les hooks pre-commit échouent**
- Lisez le message d'erreur, il indique souvent comment corriger
- Les hooks corrigent souvent automatiquement (comme le formatage)
- Après correction, réessayez le commit
- En dernier recours (déconseillé) : `git commit --no-verify`

**`mise: command not found`**
- Réinstallez mise : `curl https://mise.run | sh`
- Activez mise dans votre shell (voir section "Développement en Local")
- Redémarrez votre terminal
- Vérifiez : `which mise`

**Les tâches mise ne se trouvent pas**
- Vérifiez que vous êtes dans le bon dossier : `pwd`
- Vérifiez MISE_ENV : `echo $MISE_ENV` (doit être `development` pour les tâches locales)
- Listez les tâches disponibles : `mise tasks`
- Certaines tâches n'existent qu'en mode development

**Docker compose échoue pour local:up**
- Vérifiez que Docker est installé et démarré : `docker ps`
- Lancez d'abord `mise run local:deploy` pour générer les fichiers
- Vérifiez les logs : `mise run local:logs`
- Les fichiers générés sont dans `ci/ansible/generated/local/`

**uv sync échoue**
- Vérifiez Python : `mise which python` (doit être 3.14+)
- Supprimez le venv : `rm -rf .venv`
- Réinstallez : `mise run uv:sync`

**MISE_ENV n'est pas persistant**
- Ajoutez dans votre `~/.bashrc` ou `~/.zshrc` :
  ```bash
  export MISE_ENV=development
  ```
- Ou créez un fichier `.env` à la racine du projet :
  ```
  MISE_ENV=development
  ```
  (mise le chargera automatiquement)

### Contacts utiles

- **Support technique** : Votre équipe IT
- **Questions sur le template** : arnaud.hatzenbuhler@neosoft.fr
- **GitLab ne marche pas** : Votre responsable IT

## 💡 Astuces et bonnes pratiques

### Pour vos slides

- **Faites simple** : Pas trop de texte sur un slide
- **Utilisez des images** : Elles sont plus parlantes que du texte
- **Testez avant** : Mettez en ligne une fois pour voir si tout marche
- **Regardez l'exemple** : Le fichier `slides.example.md` montre plein d'astuces

### Pour l'environnement

- **Testez l'environnement vous-même** : Connectez-vous comme si vous étiez un participant
- **Préparez des exercices simples** : Mettez-les dans `formation/tp/`
- **N'oubliez pas d'éteindre** : Pour ne pas gaspiller de ressources

### Organisation

- **Créez votre formation quelques jours avant** : Ça vous laisse le temps de tester
- **Gardez une copie de vos mots de passe** : Notez-les quelque part de sûr
- **Faites des captures d'écran** : Pour vous souvenir où sont les boutons dans GitLab

### Astuces spéciales Windows

**Utilisez VS Code (c'est gratuit !)**
- Téléchargez-le sur https://code.visualstudio.com/
- Il gère Git automatiquement (pas besoin de taper des commandes)
- Il colore le Markdown (vos slides sont plus faciles à lire)
- Il peut vous montrer un aperçu des slides en Markdown

**Installez Git for Windows**
- Téléchargez sur https://git-scm.com/download/win
- Installez avec les options par défaut
- Ça vous permettra d'envoyer vos modifications sur GitLab

**Pas besoin de WSL**
- WSL (Windows Subsystem for Linux) n'est PAS nécessaire pour créer des formations
- Vous pouvez tout faire avec Windows natif et VS Code
- WSL est utile seulement si vous voulez tester localement (optionnel)

**Utilisez l'Explorateur Windows**
- Vous pouvez tout faire avec l'explorateur normal de Windows
- Pas besoin de taper des commandes si vous ne voulez pas
- Faites un clic droit sur les fichiers pour les ouvrir/éditer

**Workflow simple pour Windows :**
1. Ouvrez le dossier dans VS Code
2. Modifiez vos fichiers (slides, exercices)
3. Enregistrez (`Ctrl + S`)
4. Dans VS Code : Source Control → Tapez un message → Commit → Push
5. Sur GitLab : Lancez le pipeline
6. C'est tout ! 🎉

## 🎓 Ressources pour aller plus loin

Si vous voulez en savoir plus (optionnel, pas obligatoire !) :

- [Comment écrire en Markdown](https://www.markdownguide.org/basic-syntax/) - Pour faire de beaux slides
- [Documentation Slidev](https://sli.dev) - L'outil qui crée vos slides
- [GitLab CI/CD](https://docs.gitlab.com/ee/ci/) - Le système qui met tout en ligne
- [Documentation mise](https://mise.jit.su/) - Le gestionnaire d'outils multi-langage
- [Documentation Renovate](https://docs.renovatebot.com/) - Le robot de mise à jour des dépendances
- [uv - Python Package Manager](https://docs.astral.sh/uv/) - Le gestionnaire de paquets Python utilisé
- [Pre-commit Framework](https://pre-commit.com/) - Les hooks de qualité de code
- [Terraform by HashiCorp](https://www.terraform.io/) - L'outil d'infrastructure as code
- [Ansible Documentation](https://docs.ansible.com/) - L'outil de déploiement et configuration

---

**Bonne formation ! 🎉**

Si vous avez des questions, n'hésitez pas à demander de l'aide. Tout le monde a commencé quelque part !
