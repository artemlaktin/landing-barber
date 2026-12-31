export const scrollToElement = (id: string) => {
  const el = document.getElementById(id)
  if (el) {
    el.scrollIntoView({ behavior: 'smooth', block: 'start' })
    return
  }
  // Section is on the main page (e.g. menu used on /praca): go there, keeping the language prefix
  const lang = location.pathname.split('/')[1] || 'pl'
  location.href = `/${lang}#${id}`
}
