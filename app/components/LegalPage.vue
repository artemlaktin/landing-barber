<script setup lang="ts">
// Shared layout for legal pages; text per language from @helpers/legal (PL is binding).
import FooterSection from "@components/FooterSection.vue"
import {LEGAL_PAGES, LEGAL_UPDATED, type LegalKey, type LegalLocale} from "@helpers/legal"

const props = defineProps<{ page: LegalKey }>()
const localePath = useLocalePath()
const {t, locale} = useI18n()
const pages = computed(() => LEGAL_PAGES[(locale.value as LegalLocale)] ?? LEGAL_PAGES.pl)
const data = computed(() => pages.value[props.page])
const others = (['privacy', 'cookies', 'loyalty'] as LegalKey[]).filter(k => k !== props.page)
const paths: Record<LegalKey, string> = {
  privacy: '/polityka-prywatnosci',
  cookies: '/polityka-cookies',
  loyalty: '/regulamin-karty',
}

useSeoMeta({
  title: () => `${data.value.title} | Grizzly Barber Shop`,
  robots: 'noindex, follow',
})
</script>

<template>
  <div class="legal">
    <header class="legal__bar">
      <NuxtLink :to="localePath('/')" class="legal__back">{{ t('legal.home') }}</NuxtLink>
      <NuxtLink :to="localePath('/')" class="legal__logo">GRIZZLY</NuxtLink>
      <span/>
    </header>

    <main class="legal__main">
      <p class="legal__label">— Grizzly Barber Shop · Szczecin</p>
      <h1 class="legal__title title">{{ data.title }}</h1>
      <p class="legal__updated">{{ t('legal.updated') }}: {{ LEGAL_UPDATED.split('-').reverse().join('.') }}</p>

      <article class="legal__body" v-html="data.html"/>

      <nav class="legal__more">
        <NuxtLink v-for="k in others" :key="k" :to="localePath(paths[k])">{{ pages[k].title }} →</NuxtLink>
      </nav>
    </main>

    <FooterSection/>
  </div>
</template>

<style lang="scss" scoped>
.legal {
  background: #F4EFE6;
  color: #0E1512;
  min-height: 100vh;

  &__bar {
    position: sticky;
    top: 0;
    z-index: 20;
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    align-items: center;
    padding: 16px;
    background: #0C2319;
    color: #fff;

    @media (min-width: 1280px) { padding: 18px 80px; }

    a { color: inherit; text-decoration: none; }
  }

  &__back { font-size: 13px; color: #ffffffB2 !important; }

  &__logo {
    font-family: 'Furius', 'Spectral', serif;
    font-size: 26px;
    letter-spacing: .08em;
  }

  &__main {
    max-width: 820px;
    margin: 0 auto;
    padding: 56px 16px 80px;

    @media (min-width: 1280px) { padding: 88px 0 120px; }
  }

  &__label {
    color: #7A5824;
    font-size: 13px;
    letter-spacing: .1em;
    text-transform: uppercase;
    margin-bottom: 12px;
  }

  &__title {
    font-size: clamp(34px, 5vw, 52px);
    font-weight: 700;
    line-height: 1.1;
  }

  &__updated {
    margin: 12px 0 40px;
    color: #0E151299;
    font-size: 14px;
  }

  &__body {
    font-size: 16px;
    line-height: 1.75;

    :deep(h2) {
      margin: 40px 0 12px;
      font-family: 'Spectral', serif;
      font-size: 24px;
      font-weight: 700;
    }

    :deep(p) { margin: 0 0 14px; }

    :deep(ul), :deep(ol) { margin: 0 0 16px; padding-left: 22px; }
    :deep(ul) { list-style: disc; }
    :deep(ol) { list-style: decimal; }
    :deep(li) { margin-bottom: 6px; }

    :deep(strong) { font-weight: 600; }

    :deep(table) {
      display: block;
      overflow-x: auto;
      width: 100%;
      margin: 8px 0 20px;
      border-collapse: collapse;
      font-size: 14px;
      line-height: 1.5;
    }

    :deep(th), :deep(td) {
      padding: 10px 12px;
      border-bottom: 1px solid #0E15121F;
      text-align: left;
      vertical-align: top;
      min-width: 140px;
    }

    :deep(th) {
      background: #0C2319;
      color: #C5A367;
      font-weight: 600;
    }
  }

  &__more {
    display: flex;
    flex-wrap: wrap;
    gap: 12px 24px;
    margin-top: 48px;
    padding-top: 24px;
    border-top: 1px solid #0E15121F;

    a { color: #7A5824; font-weight: 600; text-decoration: none; }
  }
}
</style>
