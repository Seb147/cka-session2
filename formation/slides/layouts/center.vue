<!--
  Center Layout pour Neosoft Training
  Affiche le contenu centré à l'écran
  Utiliser avec: layout: center
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout center h-full w-full flex flex-col items-center justify-center p-12">
    <div class="text-center max-w-4xl">
      <slot />
    </div>
  </div>
</template>

<style scoped>
.center :deep(h1) {
  color: #051742;
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
  margin-bottom: 1.5rem;
  display: inline-block;
}

.center :deep(h2) {
  color: #051742;
}

.center :deep(p) {
  color: #495057;
  font-size: 1.25rem;
}
</style>
