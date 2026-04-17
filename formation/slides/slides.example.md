---
theme: default
title: Template Formation - Neosoft Training
author: Arnaud Hatzenbuhler
info: |
  Template Formation - Neosoft Training
  Créé avec Slidev
transition: slide-left
mdc: true
hideInToc: true
layout: cover
---

# Template Formation

**Neosoft Training**

<div class="pt-8 text-white/60">
  <span>Arnaud Hatzenbuhler</span> · <span>Janvier 2026</span>
</div>

---
layout: intro
hideInToc: true
---

# Votre formateur

**Arnaud Hatzenbuhler**

Consultant DevOps & Cloud

<div class="mt-4 flex flex-col gap-1 text-white/70">
  <a href="mailto:arnaud.hatzenbuhler@neosoft.fr">📧 arnaud.hatzenbuhler@neosoft.fr</a>
  <span>🎯 Expert Terraform, Kubernetes, CI/CD</span>
</div>

---
hideInToc: true
---

# Contenu de la formation

<Toc maxDepth="1" />

---
layout: section
---

# Layouts disponibles

Démonstration de tous les layouts Slidev

---
hideInToc: true
---

# Layout: default

Le layout par défaut avec les styles Neosoft Training.

## Sous-titre avec accent

- Premier point avec puce stylisée
- Deuxième point
- Troisième point

```bash
# Exemple de code
echo "Hello Neosoft Training!"
```

---
layout: center
hideInToc: true
---

# Layout: center

Contenu centré au milieu de l'écran

Idéal pour les messages importants ou les transitions

---
layout: two-cols
hideInToc: true
---

# Layout: two-cols

Divise le contenu en deux colonnes.

**Colonne gauche :**
- Point 1
- Point 2
- Point 3

::right::

## Colonne droite

Contenu complémentaire.

```yaml
config:
  layout: two-cols
  separator: "::right::"
```

---
layout: two-cols-header
hideInToc: true
---

# Layout: two-cols-header

Header commun qui s'étend sur les deux colonnes

::left::

## Gauche

Contenu de la colonne gauche avec plus de détails.

::right::

## Droite

Contenu de la colonne droite avec des informations complémentaires.

---
layout: image-right
image: https://images.unsplash.com/photo-1518770660439-4636190af475?w=800
hideInToc: true
---

# Layout: image-right

Image à droite, contenu à gauche.

- Parfait pour illustrer un concept
- L'image prend 50% de la largeur
- Le texte reste lisible

```yaml
layout: image-right
image: /path/to/image.jpg
```

---
layout: image-left
image: https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=800
hideInToc: true
---

# Layout: image-left

Image à gauche, contenu à droite.

- Variation du layout précédent
- Idéal pour alterner les visuels
- Garde une présentation dynamique

---
layout: image
image: https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=1200
hideInToc: true
---

# Layout: image

Image en plein écran avec texte superposé

---
layout: quote
author: "Neosoft Training"
role: "Organisme de formation"
hideInToc: true
---

"Nos formations sont basées sur le triptyque **théorie – pratique – contextualisation** pour favoriser l'appropriation des concepts."

---
layout: statement
hideInToc: true
---

L'**excellence** en formation passe par la **pratique** et l'**accompagnement personnalisé**.

---
layout: fact
hideInToc: true
---

# 90%

Des participants sont satisfaits de l'animation de nos formations

---
layout: section
hideInToc: true
---

# Éléments de style

Composants et classes utilitaires

---

# Tableau : taille réduite (text-sm)

<div class="text-sm">

| Layout     | Description   | Usage          |
| ---------- | ------------- | -------------- |
| `cover`    | Couverture    | Première slide |
| `intro`    | Présentation  | Formateur      |
| `section`  | Transition    | Entre parties  |
| `two-cols` | Deux colonnes | Comparaisons   |
| `quote`    | Citation      | Mise en valeur |
| `fact`     | Chiffre clé   | Statistiques   |
| `image-*`  | Avec image    | Illustrations  |

</div>

---

# Tableau : scale (transform scale-85)

<div class="transform scale-85 origin-top-left">

| Layout     | Description   | Usage          |
| ---------- | ------------- | -------------- |
| `cover`    | Couverture    | Première slide |
| `intro`    | Présentation  | Formateur      |
| `section`  | Transition    | Entre parties  |
| `two-cols` | Deux colonnes | Comparaisons   |
| `quote`    | Citation      | Mise en valeur |
| `fact`     | Chiffre clé   | Statistiques   |
| `image-*`  | Avec image    | Illustrations  |

</div>

---

# Tableau : scroll (overflow-auto)

<div class="overflow-auto max-h-60">

| Layout            | Description        | Usage           | Disponible |
| ----------------- | ------------------ | --------------- | :--------: |
| `cover`           | Couverture         | Première slide  |     ✅      |
| `intro`           | Présentation       | Formateur       |     ✅      |
| `section`         | Transition         | Entre parties   |     ✅      |
| `two-cols`        | Deux colonnes      | Comparaisons    |     ✅      |
| `two-cols-header` | Header + colonnes  | Comparaisons    |     ✅      |
| `quote`           | Citation           | Mise en valeur  |     ✅      |
| `fact`            | Chiffre clé        | Statistiques    |     ✅      |
| `statement`       | Affirmation        | Message fort    |     ✅      |
| `image`           | Image plein écran  | Visuels         |     ✅      |
| `image-left`      | Image à gauche     | Illustrations   |     ✅      |
| `image-right`     | Image à droite     | Illustrations   |     ✅      |

</div>

---

# Blocs de code

```typescript {all|1-3|5-8|all}
// Configuration Slidev
import { defineConfig } from 'slidev'

export default defineConfig({
  theme: 'neosoft-training',
  title: 'Ma Formation',
  author: 'Formateur'
})
```

<Arrow x1="400" y1="420" x2="230" y2="300" />

---

# Composants personnalisés

<div class="grid grid-cols-3 gap-4 mt-6">

<Card icon="🚀" title="Card">
  Composant carte avec icône et titre
</Card>

<Card icon="💡" title="Conseil">
  Parfait pour mettre en avant une idée
</Card>

<Card icon="⚠️" title="Attention">
  Pour signaler un point important
</Card>

</div>

---

# Alertes et badges

<Alert type="info">
  Ceci est une information utile pour les participants.
</Alert>

<Alert type="tip" title="Astuce">
  Utilisez les raccourcis clavier pour naviguer !
</Alert>

<Alert type="warning">
  Attention à bien sauvegarder votre travail.
</Alert>

<div class="mt-6 flex gap-2">
  <Badge type="primary">DevOps</Badge>
  <Badge type="accent">Cloud</Badge>
  <Badge type="success">Validé</Badge>
  <Badge type="warning">En cours</Badge>
</div>

---

# Étapes numérotées

<Step number="1" title="Installation" active>
  Installez les dépendances avec `npm install`
</Step>

<Step number="2" title="Configuration">
  Créez votre fichier `slides.md`
</Step>

<Step number="3" title="Lancement">
  Démarrez avec `npm run dev`
</Step>

---
layout: iframe-right
url: https://sli.dev
hideInToc: true
---

# Layout: iframe-right

Intégrez une page web directement dans vos slides.

- Documentation
- Démos live
- Applications web

```yaml
layout: iframe-right
url: https://example.com
```

---
layout: full
---

<div class="h-full w-full flex items-center justify-center" style="background: linear-gradient(135deg, #051742 0%, #00B4D8 100%);">
  <div class="text-center text-white">
    <h1 class="text-6xl font-bold mb-4">Layout: full</h1>
    <p class="text-2xl opacity-80">Utilise tout l'espace disponible</p>
  </div>
</div>

---
layout: section
color: accent
---

# Questions ?

N'hésitez pas à poser vos questions

---
layout: end
---

# Merci !

Formation dispensée par **Neosoft Training**

<div class="mt-4 text-white/60">
  Des questions ? Contactez-nous !
</div>

---
src: slides.extra.md
---
