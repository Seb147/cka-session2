# Template Slidev - Neosoft Training

Template de présentation Slidev aux couleurs de **Neosoft Training**.

## 🎨 Palette de couleurs

| Couleur       | Hex       | Usage                  |
| ------------- | --------- | ---------------------- |
| Primary       | `#051742` | Fond principal, titres |
| Primary Light | `#0a2a6e` | Variante claire        |
| Accent        | `#00B4D8` | Accents, highlights    |
| Accent Dark   | `#0077B6` | Liens, boutons         |

## 📐 Layouts disponibles

### `cover`
Slide de couverture avec gradient et logo.

```md
---
layout: cover
---
# Titre de la formation
```

### `intro`
Présentation du formateur.

```md
---
layout: intro
image: /path/to/photo.jpg  # optionnel
---
# Votre formateur
**Nom Prénom**
```

### `section`
Transition entre grandes parties.

```md
---
layout: section
color: primary  # ou 'accent'
---
# Nouvelle section
```

### `quote`
Citation mise en valeur.

```md
---
layout: quote
author: "Nom Auteur"
role: "Fonction"
---
"Votre citation ici"
```

### `fact`
Chiffre clé ou statistique.

```md
---
layout: fact
---
# 90%
Des participants satisfaits
```

### `two-cols`
Deux colonnes côte à côte.

```md
---
layout: two-cols
---
# Colonne gauche
Contenu...

::right::
## Colonne droite
Contenu...
```

### `image-right`
Texte à gauche, image à droite.

```md
---
layout: image-right
image: /path/to/image.jpg
---
# Titre
Contenu à gauche
```

### `end`
Slide de fin avec liens.

```md
---
layout: end
---
# Merci !
```

## 🧩 Composants

### `<Badge>`
```vue
<Badge type="primary">DevOps</Badge>
<Badge type="accent">Nouveau</Badge>
<Badge type="success">Validé</Badge>
<Badge type="warning">Attention</Badge>
<Badge type="danger">Important</Badge>
```

### `<Card>`
```vue
<Card icon="🚀" title="Titre">
  Description de la carte
</Card>
```

### `<Alert>`
```vue
<Alert type="info">Message d'information</Alert>
<Alert type="tip" title="Astuce">Un conseil utile</Alert>
<Alert type="warning">Attention à ce point</Alert>
<Alert type="danger">Point critique</Alert>
```

### `<Step>`
```vue
<Step number="1" title="Première étape" active>
  Description de l'étape
</Step>
<Step number="2" title="Deuxième étape">
  Description
</Step>
```

### `<IconBox>`
```vue
<IconBox icon="🎯" size="lg" />
```

## 🚀 Utilisation

```bash
# Installation des dépendances
npm install

# Lancer en mode développement
npm run dev

# Construire pour la production
npm run build

# Exporter en PDF
npm run export-pdf
```

## 📁 Structure

```
slides/
├── components/      # Composants Vue réutilisables
│   ├── Alert.vue
│   ├── Badge.vue
│   ├── Card.vue
│   ├── IconBox.vue
│   └── Step.vue
├── layouts/         # Layouts personnalisés
│   ├── cover.vue
│   ├── end.vue
│   ├── fact.vue
│   ├── image-right.vue
│   ├── intro.vue
│   ├── quote.vue
│   ├── section.vue
│   └── two-cols.vue
├── styles/          # Styles CSS
│   └── main.css
├── images/          # Images locales
├── global-bottom.vue
├── package.json
├── slides.md        # Contenu principal
└── slides.extra.md  # Slides additionnelles
```

## ✨ Fonctionnalités

- ✅ Layouts personnalisés aux couleurs Neosoft Training
- ✅ Footer avec logo et pagination
- ✅ Composants réutilisables (Badge, Card, Alert, Step)
- ✅ Support du mode sombre
- ✅ Styles pour code, tableaux, listes
- ✅ Export PDF
- ✅ Responsive
