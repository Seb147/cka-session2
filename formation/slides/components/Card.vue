<!--
  Card Component pour Neosoft Training
-->
<script setup lang="ts">
defineProps<{
  icon?: string
  title?: string
}>()
</script>

<template>
  <div
    class="p-5 rounded-xl shadow-lg border border-gray-200"
    style="background: white;"
  >
    <div
      v-if="icon"
      class="w-12 h-12 rounded-lg flex items-center justify-center mb-4 text-2xl"
      style="background: linear-gradient(135deg, #00B4D8 0%, #0077B6 100%);"
    >
      {{ icon }}
    </div>
    <h3
      v-if="title"
      class="font-semibold text-lg mb-2"
      style="color: #051742;"
    >
      {{ title }}
    </h3>
    <div class="text-sm opacity-80">
      <slot />
    </div>
  </div>
</template>
