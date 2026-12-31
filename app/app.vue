<script setup lang="ts">
import CookieBanner from "@components/CookieBanner.vue"
import Header from "@components/Header.vue"
import HeaderDesktop from "@components/HeaderDesktop.vue"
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
    <!-- One shared header for every page -->
    <Header />
    <HeaderDesktop />
    <NuxtPage />
    <CookieBanner />
  </div>
</template>
