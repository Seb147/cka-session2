<!--
  Iframe Right Layout pour Neosoft Training
  Contenu à gauche, iframe à droite
  Utiliser avec: layout: iframe-right
-->
<script setup lang="ts">
defineProps<{
  url: string
  class?: string
}>()
</script>

<template>
  <div class="slidev-layout iframe-right h-full w-full grid grid-cols-2 gap-0">
    <!-- Content -->
    <div
      class="flex flex-col justify-center p-12 border-r-2 border-gray-200"
      :class="$props.class"
    >
      <slot />
    </div>

    <!-- Iframe -->
    <div class="relative overflow-hidden">
      <iframe
        :src="url"
        class="w-full h-full border-0"
        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
        allowfullscreen
      />
    </div>
  </div>
</template>

<style scoped>
.iframe-right :deep(h1),
.iframe-right :deep(h2) {
  color: #051742;
}

.iframe-right :deep(h1) {
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
}
</style>
