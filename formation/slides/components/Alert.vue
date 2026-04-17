<!--
  Alert/Callout Component pour Neosoft Training
-->
<script setup lang="ts">
defineProps<{
  type?: 'info' | 'tip' | 'warning' | 'danger'
  title?: string
}>()

const styles = {
  info: {
    bg: 'background: linear-gradient(135deg, #051742 0%, #0a2a6e 100%);',
    icon: 'ℹ️',
    title: 'Information'
  },
  tip: {
    bg: 'background: linear-gradient(135deg, #0077B6 0%, #00B4D8 100%);',
    icon: '💡',
    title: 'Conseil'
  },
  warning: {
    bg: 'background: linear-gradient(135deg, #FFC107 0%, #FFD54F 100%); color: #051742;',
    icon: '⚠️',
    title: 'Attention'
  },
  danger: {
    bg: 'background: linear-gradient(135deg, #DC3545 0%, #E57373 100%);',
    icon: '🚨',
    title: 'Important'
  },
}
</script>

<template>
  <div
    class="p-4 rounded-lg text-white my-4"
    :style="styles[type || 'info'].bg"
  >
    <div class="flex items-start gap-3">
      <span class="text-xl">{{ styles[type || 'info'].icon }}</span>
      <div>
        <strong class="block mb-1">{{ title || styles[type || 'info'].title }}</strong>
        <slot />
      </div>
    </div>
  </div>
</template>
