<script setup lang="ts">
import { useSlideContext } from '@slidev/client'
import { computed } from 'vue'

const { $page, $slidev } = useSlideContext()

// Don't show on cover/intro slides
const isSpecialLayout = computed(() => {
  const layout = $slidev.nav.currentLayout
  return ['cover', 'intro', 'end'].includes(layout || '')
})

// Get current page and total pages
const currentPage = computed(() => $page.value)
const totalPages = computed(() => $slidev.nav.total)
</script>

<template>
  <footer
    v-if="!isSpecialLayout"
    class="absolute bottom-0 left-0 right-0 px-6 py-3 flex items-center justify-between"
    style="background: linear-gradient(90deg, #051742 0%, #0a2a6e 100%);"
  >
    <!-- Left: Logo -->
    <a
      href="https://www.neosoft-training.fr/"
      target="_blank"
      rel="noopener noreferrer"
      class="flex items-center gap-2 opacity-90 hover:opacity-100 transition-opacity"
    >
      <img
        src="https://www.neosoft-training.fr/wp-content/themes/neosoft-training/dist/images/logo-neosoft-training-white.svg"
        alt="Neosoft Training"
        class="h-6"
      />
    </a>

    <!-- Center: Decorative accent line -->
    <div
      class="flex-1 mx-8 h-0.5 rounded"
      style="background: linear-gradient(90deg, transparent, #00B4D8, transparent);"
    />

    <!-- Right: Page indicator -->
    <div class="flex items-center gap-3 text-white text-sm font-medium">
      <span class="opacity-70">{{ currentPage }}</span>
      <span class="opacity-40">/</span>
      <span class="opacity-70">{{ totalPages }}</span>
    </div>
  </footer>
</template>

<style scoped>
footer a img {
  filter: drop-shadow(0 1px 2px rgba(0, 0, 0, 0.2));
}
</style>
