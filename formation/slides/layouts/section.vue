<!--
  Section Layout pour Neosoft Training
  Idéal pour les transitions entre grandes parties
  Utiliser avec: layout: section
-->
<script setup lang="ts">
defineProps<{
  color?: 'primary' | 'accent'
}>()
</script>

<template>
  <div class="slidev-layout section h-full w-full flex flex-col items-center justify-center relative overflow-hidden">
    <!-- Background -->
    <div
      class="absolute inset-0 z-0"
      :style="{
        background: color === 'accent'
          ? 'linear-gradient(135deg, #0077B6 0%, #00B4D8 100%)'
          : 'linear-gradient(135deg, #051742 0%, #0a2a6e 100%)'
      }"
    />

    <!-- Decorative circles -->
    <div class="absolute inset-0 z-0 overflow-hidden">
      <div
        class="absolute -right-20 -bottom-20 w-80 h-80 rounded-full opacity-10"
        style="background: radial-gradient(circle, white 0%, transparent 70%);"
      />
      <div
        class="absolute -left-10 top-10 w-40 h-40 rounded-full opacity-10"
        style="background: radial-gradient(circle, white 0%, transparent 70%);"
      />
    </div>

    <!-- Content -->
    <div class="relative z-10 text-center px-16 max-w-4xl">
      <slot />
    </div>

    <!-- Logo bottom center -->
    <div class="absolute bottom-6 z-10">
      <img
        src="https://www.neosoft-training.fr/wp-content/themes/neosoft-training/dist/images/logo-neosoft-training-white.svg"
        alt="Neosoft Training"
        class="h-6 opacity-40"
      />
    </div>
  </div>
</template>

<style scoped>
.section :deep(h1) {
  color: white !important;
  border-bottom: none !important;
  font-size: 4rem;
  font-weight: 700;
  margin-bottom: 1.5rem;
  position: relative;
}

.section :deep(h1)::after {
  content: '';
  display: block;
  width: 120px;
  height: 4px;
  background: #00B4D8;
  margin: 1.5rem auto 0;
  border-radius: 2px;
}

.section :deep(p) {
  color: rgba(255, 255, 255, 0.8) !important;
  font-size: 1.5rem;
}
</style>
