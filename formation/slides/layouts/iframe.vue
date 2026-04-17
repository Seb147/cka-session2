<!--
  Iframe Layout pour Neosoft Training
  Affiche une page web en plein écran
  Utiliser avec: layout: iframe
-->
<script setup lang="ts">
defineProps<{
  url: string
}>()
</script>

<template>
  <div class="slidev-layout iframe h-full w-full">
    <iframe
      :src="url"
      class="w-full h-full border-0"
      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
      allowfullscreen
    />
  </div>
</template>

<style scoped>
.iframe {
  padding: 0;
}
</style>
