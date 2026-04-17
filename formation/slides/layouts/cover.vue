<!--
  Cover Layout pour Neosoft Training
  Utiliser avec: layout: cover
-->
<script setup lang="ts">
defineProps<{
  background?: string
}>()
</script>

<template>
  <div class="slidev-layout cover h-full w-full flex flex-col justify-center relative overflow-hidden">
    <!-- Background gradient -->
    <div
      class="absolute inset-0 z-0"
      :style="{
        background: background || 'linear-gradient(135deg, #051742 0%, #0077B6 100%)'
      }"
    />

    <!-- Decorative elements -->
    <div class="absolute inset-0 z-0 overflow-hidden">
      <!-- Large circle -->
      <div
        class="absolute -right-32 -top-32 w-96 h-96 rounded-full opacity-10"
        style="background: radial-gradient(circle, #00B4D8 0%, transparent 70%);"
      />
      <!-- Small circle -->
      <div
        class="absolute left-1/4 bottom-20 w-48 h-48 rounded-full opacity-10"
        style="background: radial-gradient(circle, #00B4D8 0%, transparent 70%);"
      />
      <!-- Line decoration -->
      <div
        class="absolute bottom-0 left-0 right-0 h-1"
        style="background: linear-gradient(90deg, transparent, #00B4D8, transparent);"
      />
    </div>

    <!-- Logo in top left -->
    <div class="absolute top-8 left-8 z-10">
      <img
        src="https://www.neosoft-training.fr/wp-content/themes/neosoft-training/dist/images/logo-neosoft-training-white.svg"
        alt="Neosoft Training"
        class="h-10 opacity-90"
      />
    </div>

    <!-- Content -->
    <div class="relative z-10 px-16 py-8">
      <slot />
    </div>

    <!-- Bottom info -->
    <div class="absolute bottom-8 right-8 z-10 text-white/60 text-sm">
      <slot name="footer" />
    </div>
  </div>
</template>

<style scoped>
.cover :deep(h1) {
  color: white !important;
  border-bottom: 3px solid #00B4D8 !important;
  font-size: 3.5rem;
  font-weight: 700;
  padding-bottom: 1rem;
  margin-bottom: 1.5rem;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
}

.cover :deep(p) {
  color: rgba(255, 255, 255, 0.85) !important;
  font-size: 1.5rem;
}

.cover :deep(a) {
  color: #48CAE4 !important;
}
</style>
