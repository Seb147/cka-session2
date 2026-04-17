<!--
  Quote Layout pour Neosoft Training
  Idéal pour les citations importantes
  Utiliser avec: layout: quote
-->
<script setup lang="ts">
defineProps<{
  author?: string
  role?: string
}>()
</script>

<template>
  <div class="slidev-layout quote h-full w-full flex items-center justify-center relative overflow-hidden">
    <!-- Background -->
    <div
      class="absolute inset-0 z-0"
      style="background: linear-gradient(180deg, #F8F9FA 0%, #E9ECEF 100%);"
    />

    <!-- Large quote decoration -->
    <div
      class="absolute left-10 top-10 text-[200px] leading-none font-serif opacity-10 z-0"
      style="color: #051742;"
    >
      "
    </div>

    <!-- Content -->
    <div class="relative z-10 px-20 max-w-4xl">
      <blockquote class="relative">
        <div
          class="absolute -left-6 top-0 bottom-0 w-1 rounded"
          style="background: linear-gradient(180deg, #00B4D8 0%, #0077B6 100%);"
        />
        <slot />

        <footer v-if="author" class="mt-6 flex items-center gap-4">
          <div
            class="w-12 h-12 rounded-full flex items-center justify-center"
            style="background: linear-gradient(135deg, #051742 0%, #0a2a6e 100%);"
          >
            <svg class="w-6 h-6 text-white" fill="currentColor" viewBox="0 0 24 24">
              <path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/>
            </svg>
          </div>
          <div>
            <div class="font-semibold" style="color: #051742;">{{ author }}</div>
            <div v-if="role" class="text-sm opacity-70">{{ role }}</div>
          </div>
        </footer>
      </blockquote>
    </div>

    <!-- Logo bottom right -->
    <div class="absolute bottom-6 right-6 z-10">
      <img
        src="https://www.neosoft-training.fr/wp-content/themes/neosoft-training/dist/images/logo-neosoft-training-white.svg"
        alt="Neosoft Training"
        class="h-6 opacity-30"
        style="filter: brightness(0);"
      />
    </div>
  </div>
</template>

<style scoped>
.quote :deep(p) {
  color: #343A40 !important;
  font-size: 1.75rem;
  font-style: italic;
  line-height: 1.6;
}
</style>
