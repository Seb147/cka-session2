<!--
  Default Layout pour Neosoft Training
  Layout de base stylisé
  Utiliser avec: layout: default (ou sans spécifier de layout)
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout default h-full w-full p-12">
    <slot />
  </div>
</template>

<style scoped>
.default :deep(h1) {
  color: #051742;
  font-weight: 700;
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
  margin-bottom: 1.5rem;
}

.default :deep(h2) {
  color: #051742;
  font-weight: 600;
  position: relative;
  padding-left: 1rem;
}

.default :deep(h2)::before {
  content: '';
  position: absolute;
  left: 0;
  top: 0.2em;
  height: 1em;
  width: 4px;
  background: #00B4D8;
  border-radius: 2px;
}

.default :deep(h3) {
  color: #0a2a6e;
  font-weight: 600;
}
</style>
