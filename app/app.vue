<script setup lang="ts">
import CookieBanner from "@components/CookieBanner.vue"
const i18nHead = useLocaleHead()

useHead({
  htmlAttrs: () => ({ lang: i18nHead.value.htmlAttrs?.lang }),
  link: () => i18nHead.value.link ?? [],
  meta: () => i18nHead.value.meta ?? [],
})
</script>

<template>
  <div>
    <NuxtRouteAnnouncer />
    <NuxtPage />
    <CookieBanner />
  </div>
</template>
