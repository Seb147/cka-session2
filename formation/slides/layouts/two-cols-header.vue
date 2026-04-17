<!--
  Two Cols Header Layout pour Neosoft Training
  Header commun + deux colonnes
  Utiliser avec: layout: two-cols-header
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout two-cols-header h-full w-full flex flex-col p-12">
    <!-- Header spanning both columns -->
    <div class="mb-6">
      <slot />
    </div>

    <!-- Two columns -->
    <div class="flex-1 grid grid-cols-2 gap-8">
      <div class="col-left pr-6 border-r-2 border-gray-200">
        <slot name="left" />
      </div>
      <div class="col-right pl-2">
        <slot name="right" />
      </div>
    </div>
  </div>
</template>

<style scoped>
.two-cols-header :deep(h1) {
  color: #051742;
  border-bottom: 3px solid #00B4D8;
  padding-bottom: 0.5rem;
}

.two-cols-header :deep(h2) {
  color: #051742;
  position: relative;
}

.two-cols-header :deep(h2)::before {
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
