<!--
  Image Left Layout pour Neosoft Training
  Image à gauche, contenu à droite
  Utiliser avec: layout: image-left
-->
<script setup lang="ts">
defineProps<{
  image: string
  backgroundSize?: string
  class?: string
}>()
</script>

<template>
  <div class="slidev-layout image-left h-full w-full grid grid-cols-2 gap-0 pb-14">
    <!-- Image -->
    <div class="relative overflow-hidden">
      <div
        class="absolute inset-0 bg-cover bg-center"
        :style="{
          backgroundImage: `url(${image})`,
          backgroundSize: backgroundSize || 'cover'
        }"
      />
      <div
        class="absolute inset-0"
        style="background: linear-gradient(270deg, white 0%, transparent 20%);"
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
.image-left :deep(h1),
.image-left :deep(h2) {
  color: #051742;
}

.image-left :deep(h1) {
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
}
</style>
