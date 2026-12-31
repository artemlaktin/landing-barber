<script setup lang="ts">
// Recruitment page — "Masz talent? Zgłoś się do Grizzly."
import FooterSection from "@components/FooterSection.vue"
import {LOCATIONS} from "@helpers/contacts"
import {APPLY_ENDPOINT, CONTACT_CHANNELS, RECRUITMENT_PHOTOS, TURNSTILE_SITE_KEY, type ContactChannel} from "@helpers/recruitment"

const {t} = useI18n()
const localePath = useLocalePath()

useSeoMeta({
  title: () => t('praca.seo_title'),
  description: () => t('praca.seo_description'),
})

// Vacancy for Google (JobPosting). Text = praca.job_description, also shown above the form.
const JOB_POSTED = '2026-12-31'
const JOB_VALID_THROUGH = '2027-06-30' // extend when the recruitment goes on
const jobPosting = computed(() => ({
  '@context': 'https://schema.org',
  '@type': 'JobPosting',
  title: t('praca.job_title'),
  description: `<p>${t('praca.job_description')}</p>`,
  datePosted: JOB_POSTED,
  validThrough: `${JOB_VALID_THROUGH}T23:59`,
  hiringOrganization: {
    '@type': 'Organization',
    name: 'Grizzly Barber Shop',
    sameAs: 'https://grizzlybarber.pl',
    logo: 'https://grizzlybarber.pl/img/brand/grizzlybarber-og.jpg',
  },
  jobLocation: LOCATIONS.map(l => ({
    '@type': 'Place',
    address: {
      '@type': 'PostalAddress',
      streetAddress: l.address,
      addressLocality: 'Szczecin',
      postalCode: l.postalCode,
      addressCountry: 'PL',
    },
  })),
  directApply: true,
}))
useHead({script: [{type: 'application/ld+json', innerHTML: () => JSON.stringify(jobPosting.value)}]})

const form = reactive({
  name: '',
  phone: '',
  channel: 'WhatsApp' as ContactChannel,
  contact: '',
  about: '',
  consent: false,
  website: '', // honeypot — real people never fill it
})
// Phone: country picked from a list; number length checked per country, digits grouped by 3.
// European countries only. [ISO region, code, min, max] — min/max = digits after the country code. Names come from the browser in the page language.
const COUNTRIES: [string, string, number, number][] = [
  ['PL', '48', 9, 9], ['UA', '380', 9, 9], ['BY', '375', 9, 9], ['DE', '49', 10, 11], ['CZ', '420', 9, 9], ['SK', '421', 9, 9],
  ['LT', '370', 8, 8], ['LV', '371', 8, 8], ['EE', '372', 7, 8], ['MD', '373', 8, 8], ['RO', '40', 9, 9], ['BG', '359', 8, 9],
  ['HU', '36', 8, 9], ['AT', '43', 10, 13], ['GB', '44', 10, 10], ['NL', '31', 9, 9], ['BE', '32', 8, 9], ['FR', '33', 9, 9],
  ['ES', '34', 9, 9], ['IT', '39', 9, 10], ['DK', '45', 8, 8], ['SE', '46', 7, 9], ['NO', '47', 8, 8], ['FI', '358', 6, 10],
  ['CH', '41', 9, 9], ['IE', '353', 9, 9], ['PT', '351', 9, 9], ['GR', '30', 10, 10], ['HR', '385', 8, 9], ['SI', '386', 8, 8],
  ['RS', '381', 8, 9],
]
const {locale} = useI18n()
const flag = (iso: string) => String.fromCodePoint(...[...iso].map(c => 0x1F1E6 + c.charCodeAt(0) - 65))
const countryOptions = computed(() => {
  let names: Intl.DisplayNames | null = null
  try { names = new Intl.DisplayNames([locale.value], {type: 'region'}) } catch { /* old browser */ }
  // Flag and code only; the country name is a hover tooltip
  return COUNTRIES.map(([iso, code], i) => ({value: String(i), label: `${flag(iso)} +${code}`, title: names?.of(iso) ?? iso}))
})
const cc = ref('0') // index in COUNTRIES or 'other'
const ccOther = ref('+')
function country() {
  if (cc.value !== 'other') { const [, code, min, max] = COUNTRIES[+cc.value]!; return {code, min, max} }
  return {code: ccOther.value.replace(/\D/g, ''), min: 6, max: 12}
}
function formatNumber() {
  const d = form.phone.replace(/\D/g, '').slice(0, country().max)
  form.phone = (d.match(/.{1,3}/g) ?? []).join(' ')
}
function phoneOk() {
  const {code, min, max} = country(), n = form.phone.replace(/\D/g, '').length
  return code.length > 0 && n >= min && n <= max
}
function onPhoneInput(e: Event) {
  if (!(e as InputEvent).inputType?.startsWith('delete')) formatNumber()
}
const fullPhone = () => `+${country().code} ${form.phone}`

// Anti-bot check (Cloudflare Turnstile): usually passes by itself, no puzzles
useHead({script: [{src: 'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit', async: true, defer: true}]})
const captchaBox = ref<HTMLElement | null>(null)
const captchaToken = ref('')
let captchaId: string | undefined
function renderCaptcha() {
  const ts = (window as any).turnstile
  if (!ts || !captchaBox.value) return void setTimeout(renderCaptcha, 300)
  captchaId = ts.render(captchaBox.value, {
    sitekey: TURNSTILE_SITE_KEY,
    language: locale.value,
    theme: 'dark',
    callback: (tok: string) => { captchaToken.value = tok },
    'expired-callback': () => { captchaToken.value = '' },
    'error-callback': () => { captchaToken.value = '' },
  })
}
onMounted(renderCaptcha)
function resetCaptcha() {
  captchaToken.value = ''
  try { (window as any).turnstile?.reset(captchaId) } catch { /* not loaded */ }
}

const state = ref<'idle' | 'sending' | 'done' | 'error'>('idle')
const touched = ref(false)

const valid = computed(() =>
  form.name.trim().length > 1 &&
  phoneOk() &&
  form.contact.trim().length > 1 &&
  form.consent &&
  !!captchaToken.value,
)

function scrollToForm() {
  document.getElementById('zgloszenie')?.scrollIntoView({behavior: 'smooth'})
}

async function submit() {
  touched.value = true
  if (!valid.value || state.value === 'sending') return
  if (form.website) { state.value = 'done'; return }
  state.value = 'sending'
  try {
    if (APPLY_ENDPOINT) {
      const res = await fetch(APPLY_ENDPOINT, {
        method: 'POST',
        headers: {'Content-Type': 'text/plain;charset=utf-8'},
        body: JSON.stringify({
          name: form.name.trim(),
          phone: fullPhone(),
          channel: form.channel,
          contact: form.contact.trim(),
          about: form.about.trim().slice(0, 2000),
          page: location.pathname,
          captcha: captchaToken.value,
        }),
      })
      const answer = await res.json().catch(() => ({}))
      if (!answer.ok) throw new Error(answer.code || 'send')
    } else {
      await new Promise(r => setTimeout(r, 600)) // demo mode
    }
    state.value = 'done'
  } catch {
    state.value = 'error'
    resetCaptcha()
  }
}
</script>

<template>
  <div class="praca">
    <section class="praca__hero" :style="{ backgroundImage: `url(${RECRUITMENT_PHOTOS[0]})` }">
      <div class="praca__hero-inner">
        <p class="praca__label">{{ t('praca.label') }}</p>
        <h1 class="praca__title title">
          {{ t('praca.title_1') }}<br><span>{{ t('praca.title_2') }}</span>
        </h1>
        <button type="button" class="praca__down" :aria-label="t('praca.apply')" @click="scrollToForm">
          <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
               stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>
        </button>
      </div>
    </section>

    <section id="zgloszenie" class="praca__form-wrap">
      <div v-if="state === 'done'" class="praca__done">
        <h2 class="praca__h2 title">{{ t('praca.done_title') }}</h2>
        <p>{{ t('praca.done_text') }}</p>
      </div>

      <form v-else class="praca__form" novalidate @submit.prevent="submit">
        <h2 class="praca__h2 title">{{ t('praca.form_title') }}</h2>
        <p class="praca__lead">{{ t('praca.job_description') }}</p>

        <label class="praca__field">
          <span>{{ t('praca.name') }} *</span>
          <input v-model="form.name" type="text" autocomplete="given-name" maxlength="80"
                 :class="{ 'is-error': touched && form.name.trim().length < 2 }">
        </label>

        <div class="praca__field">
          <label for="praca-phone">{{ t('praca.phone') }} *</label>
          <div class="praca__tel">
            <select v-model="cc" :aria-label="t('praca.country')" @change="formatNumber">
              <option v-for="o in countryOptions" :key="o.value" :value="o.value" :title="o.title">{{ o.label }}</option>
              <option value="other" :title="t('praca.country_other')">🌍 +…</option>
            </select>
            <input v-if="cc === 'other'" v-model="ccOther" class="praca__cc" type="text" inputmode="tel" maxlength="4"
                   :aria-label="t('praca.country')" @input="ccOther = '+' + ccOther.replace(/\D/g, '').slice(0, 3)">
            <input id="praca-phone" v-model="form.phone" type="tel" inputmode="numeric" autocomplete="tel-national"
                   placeholder="500 600 700" :class="{ 'is-error': touched && !phoneOk() }"
                   @input="onPhoneInput" @blur="formatNumber">
          </div>
        </div>

        <div class="praca__field">
          <span>{{ t('praca.contact') }} *</span>
          <div class="praca__channels" role="radiogroup">
            <button v-for="c in CONTACT_CHANNELS" :key="c" type="button" role="radio" :aria-checked="form.channel === c"
                    class="praca__chip" :class="{ 'is-active': form.channel === c }" @click="form.channel = c">
              {{ c }}
            </button>
          </div>
          <input v-model="form.contact" type="text" maxlength="80" :placeholder="t('praca.contact_placeholder')"
                 :aria-label="t('praca.contact')"
                 :class="{ 'is-error': touched && form.contact.trim().length < 2 }">
        </div>

        <label class="praca__field">
          <span>{{ t('praca.about') }}</span>
          <textarea v-model="form.about" rows="5" maxlength="2000" :placeholder="t('praca.about_placeholder')"/>
        </label>

        <input v-model="form.website" class="praca__hp" type="text" tabindex="-1" autocomplete="off" aria-hidden="true">

        <label class="praca__consent" :class="{ 'is-error': touched && !form.consent }">
          <input v-model="form.consent" type="checkbox">
          <span>
            {{ t('praca.consent') }}
            <NuxtLink :to="localePath('/polityka-prywatnosci')" target="_blank">{{ t('praca.privacy') }}</NuxtLink>
          </span>
        </label>

        <p v-if="touched && !valid" class="praca__hint">{{ t('praca.required') }}</p>
        <p v-if="state === 'error'" class="praca__hint">{{ t('praca.error') }}</p>

        <div ref="captchaBox" class="praca__captcha" />
        <p v-if="touched && !captchaToken" class="praca__captcha-hint">{{ t('praca.captcha') }}</p>

        <button type="submit" class="praca__btn praca__btn--wide" :disabled="state === 'sending'">
          {{ state === 'sending' ? t('praca.sending') : t('praca.submit') }}
        </button>
      </form>
    </section>

    <FooterSection/>
  </div>
</template>

<style lang="scss" scoped>
.praca {
  background: #0C2319;
  color: #fff;


  &__hero {
    position: relative;
    min-height: 82vh;
    min-height: 82svh;
    display: flex;
    align-items: flex-end;
    background-size: cover;
    background-position: center;

    &::before {
      content: '';
      position: absolute;
      inset: 0;
      background: linear-gradient(180deg, #0C231966 0%, #0C2319CC 60%, #0C2319 100%);
    }
  }

  &__hero-inner {
    position: relative;
    width: 100%;
    max-width: 1280px;
    margin: 0 auto;
    padding: 40px 16px 56px;
    @media (min-width: 1280px) { padding: 80px 80px 96px; }
  }

  &__lead {
    margin: -8px 0 8px;
    color: #ffffffB3;
    font-size: 15px;
    line-height: 1.55;
  }

  &__label {
    margin-bottom: 14px;
    color: #C5A367;
    font-size: 13px;
    letter-spacing: .12em;
    text-transform: uppercase;
  }

  &__title {
    margin-bottom: 0;
    font-size: clamp(40px, 7vw, 88px);
    font-weight: 700;
    line-height: 1.02;
    span { color: #C5A367; }
  }

  &__btn {
    display: inline-block;
    padding: 14px 34px;
    border: 0;
    border-radius: 999px;
    background: #C5A367;
    color: #132D21;
    font-size: 16px;
    font-weight: 700;
    cursor: pointer;
    transition: transform .2s, opacity .2s;
    &:hover { transform: translateY(-1px); }
    &:disabled { opacity: .6; cursor: default; }
    &--wide { width: 100%; margin-top: 8px; }
  }

  &__down {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 48px;
    height: 48px;
    margin: 28px auto 0;
    color: #C5A367;
    cursor: pointer;
    animation: praca-down 1.8s ease-in-out infinite;
  }

  &__photos {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 4px;
    @media (min-width: 768px) { grid-template-columns: repeat(5, 1fr); }
    img { width: 100%; aspect-ratio: 1; object-fit: cover; display: block; filter: grayscale(.2); }
  }

  &__form-wrap {
    max-width: 560px;
    margin: 0 auto;
    padding: 56px 16px 72px;
    @media (min-width: 1280px) { padding: 88px 0 104px; }
  }

  &__h2 { margin-bottom: 24px; font-size: clamp(28px, 4vw, 40px); font-weight: 700; }

  &__form { display: flex; flex-direction: column; gap: 18px; }

  &__field {
    display: flex;
    flex-direction: column;
    gap: 8px;
    > span, > label { font-size: 14px; color: #ffffffCC; }

    input, textarea {
      width: 100%;
      padding: 13px 14px;
      border: 1px solid #ffffff33;
      border-radius: 8px;
      background: #ffffff0D;
      color: #fff;
      font: inherit;
      font-size: 16px;
      outline: none;
      transition: border-color .2s;
      &::placeholder { color: #ffffff66; }
      &:focus { border-color: #C5A367; }
      &.is-error { border-color: #E07A6A; }
    }
    textarea { resize: vertical; line-height: 1.5; }
  }

  &__tel {
    display: flex;
    gap: 8px;
    input { flex: 1; }

    select, .praca__cc {
      flex: none;
      padding: 13px 10px;
      border: 1px solid #ffffff33;
      border-radius: 8px;
      background: #16301F;
      color: #fff;
      font: inherit;
      font-size: 16px;
      outline: none;
      &:focus { border-color: #C5A367; }
    }
    select { max-width: 120px; }
    .praca__cc { flex: none; width: 80px; }
  }

  &__channels { display: flex; gap: 8px; flex-wrap: wrap; }

  &__chip {
    padding: 8px 16px;
    border: 1px solid #ffffff33;
    border-radius: 999px;
    background: transparent;
    color: #ffffffCC;
    font-size: 14px;
    cursor: pointer;
    &.is-active { border-color: #C5A367; background: #C5A36722; color: #C5A367; }
  }

  &__hp { position: absolute; left: -9999px; width: 1px; height: 1px; opacity: 0; }

  &__captcha {
    min-height: 65px;
  }

  &__captcha-hint {
    margin: -8px 0 0;
    font-size: 13px;
    color: #E8A090;
  }

  &__consent {
    display: flex;
    gap: 10px;
    align-items: flex-start;
    font-size: 13px;
    line-height: 1.5;
    color: #ffffffB2;
    input { margin-top: 3px; accent-color: #C5A367; width: 16px; height: 16px; flex-shrink: 0; }
    a { color: #C5A367; }
    &.is-error { color: #E07A6A; }
  }

  &__hint { font-size: 13px; color: #E07A6A; }

  &__done {
    text-align: center;
    padding: 40px 0;
    p { color: #ffffffCC; font-size: 17px; line-height: 1.6; }
  }
}

@keyframes praca-down { 0%, 100% { transform: translateY(0) } 50% { transform: translateY(8px) } }
#zgloszenie { scroll-margin-top: 40px; }
</style>
