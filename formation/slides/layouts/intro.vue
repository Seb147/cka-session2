<!--
  Intro Layout pour Neosoft Training
  Idéal pour présenter le formateur
  Utiliser avec: layout: intro
-->
<script setup lang="ts">
defineProps<{
  image?: string
}>()
</script>

<template>
  <div class="slidev-layout intro h-full w-full flex items-center relative overflow-hidden">
    <!-- Background -->
    <div
      class="absolute inset-0 z-0"
      style="background: linear-gradient(135deg, #051742 0%, #0a2a6e 100%);"
    />

    <!-- Decorative elements -->
    <div class="absolute inset-0 z-0 overflow-hidden">
      <div
        class="absolute -left-20 top-1/4 w-64 h-64 rounded-full opacity-10"
        style="background: radial-gradient(circle, #00B4D8 0%, transparent 70%);"
      />
      <div
        class="absolute right-10 bottom-10 w-32 h-32 rounded-full opacity-10"
        style="background: radial-gradient(circle, #00B4D8 0%, transparent 70%);"
      />
    </div>

    <!-- Content -->
    <div class="relative z-10 flex items-center gap-12 px-16 w-full">
      <!-- Avatar placeholder (if image provided) -->
      <div
        v-if="image"
        class="flex-shrink-0"
      >
        <div
          class="w-48 h-48 rounded-full overflow-hidden border-4 border-white/20 shadow-2xl"
          style="background: linear-gradient(135deg, #00B4D8 0%, #0077B6 100%);"
        >
          <img
            :src="image"
            :alt="'Photo formateur'"
            class="w-full h-full object-cover"
          />
        </div>
      </div>

      <!-- Icon if no image -->
      <div
        v-else
        class="flex-shrink-0 w-32 h-32 rounded-full flex items-center justify-center border-4 border-white/20"
        style="background: linear-gradient(135deg, #00B4D8 0%, #0077B6 100%);"
      >
        <svg class="w-16 h-16 text-white" fill="currentColor" viewBox="0 0 24 24">
          <path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/>
        </svg>
      </div>

      <!-- Info -->
      <div class="flex-1">
        <slot />
      </div>
    </div>

    <!-- Logo bottom right -->
    <div class="absolute bottom-6 right-6 z-10">
      <img
        src="https://www.neosoft-training.fr/wp-content/themes/neosoft-training/dist/images/logo-neosoft-training-white.svg"
        alt="Neosoft Training"
        class="h-8 opacity-60"
      />
    </div>
  </div>
</template>

<style scoped>
.intro :deep(h1) {
  color: white !important;
  border-bottom: none !important;
  font-size: 2.5rem;
  font-weight: 700;
  margin-bottom: 1rem;
}

.intro :deep(p) {
  color: rgba(255, 255, 255, 0.8) !important;
  font-size: 1.25rem;
  margin-bottom: 0.5rem;
}

.intro :deep(a) {
  color: #48CAE4 !important;
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}

.intro :deep(a):hover {
  text-decoration: underline;
}
</style>
