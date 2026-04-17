<!--
  Image Layout pour Neosoft Training
  Affiche une image en plein écran
  Utiliser avec: layout: image
-->
<script setup lang="ts">
defineProps<{
  image: string
  backgroundSize?: string
}>()
</script>

<template>
  <div class="slidev-layout image h-full w-full relative">
    <div
      class="absolute inset-0 bg-cover bg-center"
      :style="{
        backgroundImage: `url(${image})`,
        backgroundSize: backgroundSize || 'cover'
      }"
    />
    <div class="absolute inset-0 flex items-center justify-center">
      <div class="relative z-10 text-center p-8">
        <slot />
      </div>
    </div>
  </div>
</template>

<style scoped>
.image :deep(h1),
.image :deep(h2),
.image :deep(p) {
  color: white;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.5);
}

.image :deep(h1) {
  border-bottom: none;
}
</style>
