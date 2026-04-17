<!--
  Iframe Left Layout pour Neosoft Training
  Iframe à gauche, contenu à droite
  Utiliser avec: layout: iframe-left
-->
<script setup lang="ts">
defineProps<{
  url: string
  class?: string
}>()
</script>

<template>
  <div class="slidev-layout iframe-left h-full w-full grid grid-cols-2 gap-0">
    <!-- Iframe -->
    <div class="relative overflow-hidden border-r-2 border-gray-200">
      <iframe
        :src="url"
        class="w-full h-full border-0"
        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
        allowfullscreen
      />
    </div>

    <!-- Content -->
    <div
      class="flex flex-col justify-center p-12"
      :class="$props.class"
    >
      <slot />
    </div>
  </div>
</template>

<style scoped>
.iframe-left :deep(h1),
.iframe-left :deep(h2) {
  color: #051742;
}

.iframe-left :deep(h1) {
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
}
</style>
