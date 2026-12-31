// Recruitment page (/praca). Hidden for now: noindex, no menu links.
// APPLY_ENDPOINT: where the form is sent. Empty = demo mode (nothing is sent, success is shown).
// Google Apps Script "Grizzly — praca (zgłoszenia)" bound to the sheet "Grizzly — kandydaci" (owner: artemlaktin@gmail.com):
// checks the Cloudflare captcha, writes a row, sends a Telegram message. Secrets live only in the script's properties.
export const APPLY_ENDPOINT = 'https://script.google.com/macros/s/AKfycbwq7_02wJ0AJEN2oQ2oFzVtylkLNWN4ZCyMXuNyhwIXweVNiEGKcEQ1y9CCh77Sr2T7/exec'

// Cloudflare Turnstile (anti-bot check). Site key is public. The secret key lives only in Google Apps Script.
// Widget "grizzlybarber.pl — praca (anty-bot)" in Cloudflare, works only on grizzlybarber.pl and www.grizzlybarber.pl.
// For local testing put Cloudflare's test key '1x00000000000000000000AA' here (always passes).
export const TURNSTILE_SITE_KEY = '0x4AAAAAAHKei_InlyXwae7g'

export const CONTACT_CHANNELS = ['WhatsApp', 'Instagram', 'Telegram'] as const
export type ContactChannel = typeof CONTACT_CHANNELS[number]

// Temporary photos (placeholders) — replace with real team/salon photos.
export const RECRUITMENT_PHOTOS = [
  '/img/brand/praca-hero.webp',
  '/img/gallery/full-grizzly.webp',
  '/img/gallery/total-look.webp',
  '/img/gallery/beard-boom.webp',
  '/img/gallery/face-ritual.webp',
  '/img/gallery/long-mane.webp',
]
