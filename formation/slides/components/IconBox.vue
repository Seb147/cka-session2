<!--
  Icon Box Component pour Neosoft Training
-->
<script setup lang="ts">
defineProps<{
  icon: string
  size?: 'sm' | 'md' | 'lg'
}>()

const sizes = {
  sm: 'w-8 h-8 text-lg',
  md: 'w-12 h-12 text-2xl',
  lg: 'w-16 h-16 text-3xl',
}
</script>

<template>
  <div
    class="inline-flex items-center justify-center rounded-xl text-white"
    :class="sizes[size || 'md']"
    style="background: linear-gradient(135deg, #00B4D8 0%, #0077B6 100%);"
  >
    {{ icon }}
  </div>
</template>
