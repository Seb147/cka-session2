<!--
  Two Columns Layout pour Neosoft Training
  Utiliser avec: layout: two-cols
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout two-cols h-full w-full grid grid-cols-2 gap-8 p-12">
    <div class="col-left border-r-2 border-gray-200 pr-8">
      <slot name="default" />
    </div>
    <div class="col-right pl-4">
      <slot name="right" />
    </div>
  </div>
</template>

<style scoped>
.two-cols :deep(h1),
.two-cols :deep(h2) {
  color: #051742;
}

.two-cols :deep(h2)::before {
  content: '';
  position: absolute;
  left: -1rem;
  top: 0.2em;
  height: 1em;
  width: 4px;
  background: #00B4D8;
  border-radius: 2px;
}
</style>
