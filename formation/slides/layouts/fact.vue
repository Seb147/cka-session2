<!--
  Fact Layout pour Neosoft Training
  Pour mettre en avant un chiffre ou fait important
  Utiliser avec: layout: fact
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout fact h-full w-full flex flex-col items-center justify-center relative overflow-hidden">
    <!-- Background -->
    <div
      class="absolute inset-0 z-0"
      style="background: linear-gradient(135deg, #F8F9FA 0%, #E9ECEF 100%);"
    />

    <!-- Decorative accent -->
    <div
      class="absolute top-0 left-0 right-0 h-2"
      style="background: linear-gradient(90deg, #051742, #00B4D8);"
    />

    <!-- Content -->
    <div class="relative z-10 text-center px-16">
      <slot />
    </div>
  </div>
</template>

<style scoped>
.fact :deep(h1) {
  color: #051742 !important;
  border-bottom: none !important;
  font-size: 6rem;
  font-weight: 800;
  margin-bottom: 1rem;
  background: linear-gradient(135deg, #051742 0%, #0077B6 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.fact :deep(p) {
  color: #495057 !important;
  font-size: 1.5rem;
}
</style>
