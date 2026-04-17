<!--
  Step/Timeline Component pour Neosoft Training
-->
<script setup lang="ts">
defineProps<{
  number: number | string
  title: string
  active?: boolean
}>()
</script>

<template>
  <div class="flex items-start gap-4 mb-4">
    <div
      class="flex-shrink-0 w-10 h-10 rounded-full flex items-center justify-center font-bold text-white"
      :style="{
        background: active
          ? 'linear-gradient(135deg, #00B4D8 0%, #0077B6 100%)'
          : '#051742'
      }"
    >
      {{ number }}
    </div>
    <div class="flex-1 pt-1">
      <h4 class="font-semibold mb-1" style="color: #051742;">{{ title }}</h4>
      <div class="text-sm opacity-80">
        <slot />
      </div>
    </div>
  </div>
</template>
