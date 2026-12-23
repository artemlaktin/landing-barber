<script setup lang="ts">
// Cookie consent banner. Non-blocking card, no overlay.
// Real Consent Mode v2 defaults must be set by the developer in nuxt.config before gtag loads.
const KEY = 'grizzly-consent'
const localePath = useLocalePath()
const {t} = useI18n()
const open = useState('cookie-banner-open', () => false)
const settings = ref(false)
const analytics = ref(false)
const el = ref<HTMLElement | null>(null)
let ro: ResizeObserver | null = null

// Reserve space at the bottom of the page so the banner never hides content.
function reserve() {
  document.body.style.paddingBottom = open.value && el.value ? `${el.value.offsetHeight + 16}px` : ''
}

function apply(granted: boolean) {
  const w = window as any
  if (typeof w.gtag === 'function') {
    w.gtag('consent', 'update', {analytics_storage: granted ? 'granted' : 'denied'})
  }
}

function save(granted: boolean) {
  try { localStorage.setItem(KEY, JSON.stringify({analytics: granted, at: new Date().toISOString()})) } catch {}
  apply(granted)
  open.value = false
  settings.value = false
}

onMounted(() => {
  let saved: any = null
  try { saved = JSON.parse(localStorage.getItem(KEY) || 'null') } catch {}
  if (saved) {
    analytics.value = !!saved.analytics
    apply(!!saved.analytics)
  } else {
    open.value = true
  }
})

watch(el, node => {
  ro?.disconnect()
  if (node && typeof ResizeObserver !== 'undefined') {
    ro = new ResizeObserver(reserve)
    ro.observe(node)
  }
  reserve()
}, {flush: 'post'})

onBeforeUnmount(() => {
  ro?.disconnect()
  document.body.style.paddingBottom = ''
})

watch(open, v => {
  if (v) {
    try { analytics.value = !!JSON.parse(localStorage.getItem(KEY) || '{}').analytics } catch {}
  }
})
</script>

<template>
  <Transition name="cookie">
    <aside v-if="open" ref="el" class="cookie" role="dialog" aria-live="polite" :aria-label="t('cookie.footer')">
      <template v-if="!settings">
        <p class="cookie__text">
          {{ t('cookie.short') }}
          <NuxtLink :to="localePath('/polityka-cookies')">{{ t('cookie.policy') }}</NuxtLink>
        </p>
        <div class="cookie__actions">
          <button type="button" class="cookie__btn cookie__btn--main" @click="save(true)">{{ t('cookie.accept') }}</button>
          <button type="button" class="cookie__btn" @click="save(false)">{{ t('cookie.necessary_only') }}</button>
          <button type="button" class="cookie__link" @click="settings = true">{{ t('cookie.settings') }}</button>
        </div>
      </template>

      <template v-else>
        <div class="cookie__row">
          <div>
            <p class="cookie__row-title">{{ t('cookie.necessary_title') }}</p>
            <p class="cookie__row-text">{{ t('cookie.necessary_text') }}</p>
          </div>
          <span class="cookie__switch cookie__switch--on cookie__switch--locked" :aria-label="t('cookie.necessary_title')"/>
        </div>
        <div class="cookie__row">
          <div>
            <p class="cookie__row-title">{{ t('cookie.stats_title') }}</p>
            <p class="cookie__row-text">{{ t('cookie.stats_text') }}</p>
          </div>
          <button
              type="button"
              class="cookie__switch"
              :class="{ 'cookie__switch--on': analytics }"
              role="switch"
              :aria-checked="analytics"
              :aria-label="t('cookie.stats_title')"
              @click="analytics = !analytics"
          />
        </div>
        <div class="cookie__actions">
          <button type="button" class="cookie__btn cookie__btn--main" @click="save(analytics)">{{ t('cookie.save') }}</button>
          <button type="button" class="cookie__btn" @click="settings = false">{{ t('cookie.back') }}</button>
        </div>
      </template>
    </aside>
  </Transition>
</template>

<style lang="scss" scoped>
.cookie {
  position: fixed;
  left: 0;
  right: 0;
  bottom: 0;
  z-index: 60;
  display: flex;
  flex-direction: column;
  gap: 8px;
  padding: 10px 14px calc(10px + env(safe-area-inset-bottom, 0px));
  border-top: 2px solid #C5A367;
  background: #0C2319F2;
  backdrop-filter: blur(6px);
  color: #fff;
  box-shadow: 0 -6px 20px rgba(0, 0, 0, .25);

  @media (min-width: 768px) {
    left: auto;
    right: 16px;
    bottom: 16px;
    width: 330px;
    padding: 12px 14px;
    border: 1px solid #C5A36740;
    border-top: 2px solid #C5A367;
    border-radius: 6px;
  }

  &__title {
    font-family: 'Spectral', serif;
    font-size: 15px;
    font-weight: 700;
  }

  &__text, &__row-text {
    color: #ffffffC0;
    font-size: 12px;
    line-height: 1.45;

    a { color: #C5A367; text-decoration: underline; }
  }

  &__actions {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 6px;
  }

  &__btn {
    padding: 6px 12px;
    border: 1px solid #C5A367;
    border-radius: 999px;
    background: transparent;
    color: #C5A367;
    font-size: 12px;
    font-weight: 600;
    line-height: 1.2;
    cursor: pointer;
    transition: background .2s, color .2s;

    &--main { background: #C5A367; color: #132D21; }
    &:hover { background: #C5A367; color: #132D21; }
    &:focus-visible { outline: 2px solid #fff; outline-offset: 2px; }
  }

  &__link {
    margin-left: auto;
    padding: 4px 0;
    border: 0;
    background: none;
    color: #ffffff99;
    font-size: 11px;
    text-decoration: underline;
    cursor: pointer;
  }

  &__row {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: 12px;
    padding-bottom: 8px;
    border-bottom: 1px solid #ffffff1A;
  }

  &__row-title { font-size: 13px; font-weight: 600; margin-bottom: 2px; }

  &__switch {
    position: relative;
    flex-shrink: 0;
    width: 40px;
    height: 22px;
    margin-top: 2px;
    border: 0;
    border-radius: 999px;
    background: #ffffff33;
    cursor: pointer;
    transition: background .2s;

    &::after {
      content: '';
      position: absolute;
      top: 3px;
      left: 3px;
      width: 16px;
      height: 16px;
      border-radius: 50%;
      background: #fff;
      transition: transform .2s;
    }

    &--on { background: #C5A367; }
    &--on::after { transform: translateX(18px); }
    &--locked { opacity: .6; cursor: default; }
  }
}

.cookie-enter-active, .cookie-leave-active { transition: opacity .25s, transform .25s; }
.cookie-enter-from, .cookie-leave-to { opacity: 0; transform: translateY(12px); }

@media (prefers-reduced-motion: reduce) {
  .cookie-enter-active, .cookie-leave-active { transition: none; }
}
</style>
