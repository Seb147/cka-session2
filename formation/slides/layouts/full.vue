<!--
  Full Layout pour Neosoft Training
  Utilise tout l'espace de l'écran
  Utiliser avec: layout: full
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout full h-full w-full">
    <slot />
  </div>
</template>

<style scoped>
.full {
  padding: 0;
}

.full :deep(h1) {
  color: #051742;
}
</style>
