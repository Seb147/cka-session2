<!--
  End/Thank You Layout pour Neosoft Training
  Utiliser avec: layout: end
-->
<script setup lang="ts">
</script>

<template>
  <div class="slidev-layout end h-full w-full flex flex-col items-center justify-center relative overflow-hidden">
    <!-- Background -->
    <div
      class="absolute inset-0 z-0"
      style="background: linear-gradient(135deg, #051742 0%, #0077B6 100%);"
    />

    <!-- Decorative elements -->
    <div class="absolute inset-0 z-0 overflow-hidden">
      <div
        class="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] rounded-full opacity-10"
        style="background: radial-gradient(circle, #00B4D8 0%, transparent 70%);"
      />
    </div>

    <!-- Logo -->
    <div class="relative z-10 mb-12">
      <img
        src="https://www.neosoft-training.fr/wp-content/themes/neosoft-training/dist/images/logo-neosoft-training-white.svg"
        alt="Neosoft Training"
        class="h-16"
      />
    </div>

    <!-- Content -->
    <div class="relative z-10 text-center px-16">
      <slot />
    </div>

    <!-- Contact info -->
    <div class="relative z-10 mt-12 flex items-center gap-8 text-white/70 text-sm">
      <a
        href="https://www.neosoft-training.fr"
        target="_blank"
        class="flex items-center gap-2 hover:text-white transition-colors"
      >
        <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
          <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-1 17.93c-3.95-.49-7-3.85-7-7.93 0-.62.08-1.21.21-1.79L9 15v1c0 1.1.9 2 2 2v1.93zm6.9-2.54c-.26-.81-1-1.39-1.9-1.39h-1v-3c0-.55-.45-1-1-1H8v-2h2c.55 0 1-.45 1-1V7h2c1.1 0 2-.9 2-2v-.41c2.93 1.19 5 4.06 5 7.41 0 2.08-.8 3.97-2.1 5.39z"/>
        </svg>
        neosoft-training.fr
      </a>
      <a
        href="https://www.linkedin.com/company/neosoft_"
        target="_blank"
        class="flex items-center gap-2 hover:text-white transition-colors"
      >
        <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
          <path d="M19 3a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h14m-.5 15.5v-5.3a3.26 3.26 0 0 0-3.26-3.26c-.85 0-1.84.52-2.32 1.3v-1.11h-2.79v8.37h2.79v-4.93c0-.77.62-1.4 1.39-1.4a1.4 1.4 0 0 1 1.4 1.4v4.93h2.79M6.88 8.56a1.68 1.68 0 0 0 1.68-1.68c0-.93-.75-1.69-1.68-1.69a1.69 1.69 0 0 0-1.69 1.69c0 .93.76 1.68 1.69 1.68m1.39 9.94v-8.37H5.5v8.37h2.77z"/>
        </svg>
        LinkedIn
      </a>
    </div>
  </div>
</template>

<style scoped>
.end :deep(h1) {
  color: white !important;
  border-bottom: none !important;
  font-size: 3rem;
  font-weight: 700;
  margin-bottom: 1rem;
}

.end :deep(p) {
  color: rgba(255, 255, 255, 0.8) !important;
  font-size: 1.25rem;
}
</style>
