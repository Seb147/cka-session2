<!--
  Statement Layout pour Neosoft Training
  Pour une affirmation/déclaration importante
  Utiliser avec: layout: statement
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout statement h-full w-full flex flex-col items-center justify-center relative overflow-hidden">
    <!-- Background -->
    <div
      class="absolute inset-0 z-0"
      style="background: linear-gradient(135deg, #F8F9FA 0%, #E9ECEF 100%);"
    />

    <!-- Accent line top -->
    <div
      class="absolute top-0 left-0 right-0 h-1"
      style="background: linear-gradient(90deg, #051742, #00B4D8);"
    />

    <!-- Large quote decoration -->
    <div
      class="absolute left-8 top-1/4 text-[150px] leading-none font-serif opacity-5 z-0"
      style="color: #051742;"
    >
      ❝
    </div>

    <!-- Content -->
    <div class="relative z-10 text-center px-20 max-w-4xl">
      <slot />
    </div>

    <!-- Accent line bottom -->
    <div
      class="absolute bottom-0 left-0 right-0 h-1"
      style="background: linear-gradient(90deg, #00B4D8, #051742);"
    />
  </div>
</template>

<style scoped>
.statement :deep(p) {
  color: #051742 !important;
  font-size: 2rem;
  font-weight: 500;
  line-height: 1.5;
}

.statement :deep(strong) {
  color: #0077B6;
}
</style>
