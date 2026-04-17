<!--
  Badge Component pour Neosoft Training
-->
<script setup lang="ts">
defineProps<{
  type?: 'primary' | 'accent' | 'success' | 'warning' | 'danger'
}>()

const colors = {
  primary: 'background: #051742; color: white;',
  accent: 'background: #00B4D8; color: #051742;',
  success: 'background: #28A745; color: white;',
  warning: 'background: #FFC107; color: #051742;',
  danger: 'background: #DC3545; color: white;',
}
</script>

<template>
  <span
    class="inline-block px-3 py-1 rounded-full text-sm font-medium"
    :style="colors[type || 'primary']"
  >
    <slot />
  </span>
</template>
