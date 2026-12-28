<script setup lang="ts">
// Logo is a separate cached file (was ~900 KB of inline SVG). Colors are built into the file.
withDefaults(defineProps<{ lazy?: boolean }>(), {lazy: false})
</script>

<template>
  <img
      class="logo-img"
      src="/img/brand/logo-engraving.svg"
      alt="Grizzly Barber Shop — Haircuts & Shaves, 2021"
      width="650"
      height="651"
      :loading="lazy ? 'lazy' : 'eager'"
      :fetchpriority="lazy ? 'auto' : 'high'"
  >
</template>
