<!--
  Image Right Layout pour Neosoft Training
  Texte à gauche, image à droite
  Utiliser avec: layout: image-right
-->
<script setup lang="ts">
defineProps<{
  image: string
  imageClass?: string
}>()
</script>

<template>
  <div class="slidev-layout image-right h-full w-full grid grid-cols-2 gap-0 pb-14">
    <!-- Content -->
    <div class="flex flex-col justify-center p-12">
      <slot />
    </div>

    <!-- Image -->
    <div
      class="relative overflow-hidden"
      :class="imageClass"
    >
      <div
        class="absolute inset-0 bg-cover bg-center"
        :style="{ backgroundImage: `url(${image})` }"
      />
      <div
        class="absolute inset-0"
        style="background: linear-gradient(90deg, white 0%, transparent 20%);"
      />
    </div>
  </div>
</template>

<style scoped>
.image-right :deep(h1),
.image-right :deep(h2) {
  color: #051742;
}

.image-right :deep(h1) {
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
}
</style>
