import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { derivePalette } from '@features/institute-site/theme/themeEngine'
import { LogoMark } from '@features/institute-site/templates/shared'
import { WEBSITE_TEMPLATES } from '@features/institute-site/templates'
import { toTemplateSite } from '@features/institute-site/siteData'
import { ORGANIZATION_LOGO_CHANGED } from '@shared/hooks/useOrganizationLogo'

const api = vi.hoisted(() => ({ get: vi.fn(), saveDraft: vi.fn(), publish: vi.fn(), restoreDefault: vi.fn() }))
const logo = vi.hoisted(() => ({ uploadOrganizationLogo: vi.fn(), removeOrganizationLogo: vi.fn() }))
const extractLogoColors = vi.hoisted(() => vi.fn())
vi.mock('@shared/services/instituteSiteApi', () => ({ organizationWebsiteThemeApi: api }))
vi.mock('@shared/services/organizationSettingsService', () => logo)
vi.mock('@features/institute-site/theme/logoPalette', async (original) => ({ ...(await original()), extractLogoColors }))
vi.mock('react-hot-toast', () => ({ default: { success: vi.fn(), error: vi.fn() } }))
vi.mock('@shared/components/PageHeader', () => ({ default: ({ title, actions }) => <header><h1>{title}</h1>{actions}</header> }))

const seeds = { primary: '#1D4ED8', secondary: '#0F766E', accent: '#F97316' }
const draft = { mode: 'custom', source: 'logo', seeds, logoPalette: Object.values(seeds), colors: derivePalette(seeds.primary, seeds.secondary, seeds.accent), typography: null }
const settings = (patch = {}) => ({
  draft, published: draft, hasUnpublishedChanges: false, version: '1', template: 'modern-academy', logoUrl: null, organizationName: 'Mahesh IT',
  websiteStatus: 'Published', tier: 'professional', canEditPalette: true, canEditTypography: true, canUsePresets: false, canUseExtendedControls: false,
  registry: { headingFonts: [], bodyFonts: [], combos: [], presets: [], scales: [], tokens: [] }, ...patch,
})
const SAVED = '/uploads/organization-logos/15_new.png'
const png = (name = 'logo.png', type = 'image/png', size = 100) => new File([new Uint8Array(size)], name, { type })

let imageSize
const RealImage = globalThis.Image
beforeEach(() => {
  ;[...Object.values(api), ...Object.values(logo), extractLogoColors].forEach((fn) => fn.mockReset())
  extractLogoColors.mockResolvedValue([{ hex: '#1D4ED8', share: 0.6 }])
  imageSize = { w: 400, h: 100 }
  URL.createObjectURL = vi.fn(() => 'blob:local-logo')
  URL.revokeObjectURL = vi.fn()
  globalThis.Image = class { set src(_) { this.naturalWidth = imageSize.w; this.naturalHeight = imageSize.h; queueMicrotask(() => (imageSize.w ? this.onload() : this.onerror())) } }
})
afterEach(() => { cleanup(); globalThis.Image = RealImage; vi.restoreAllMocks() })

const open = async (patch) => {
  api.get.mockResolvedValue(settings(patch))
  const { default: Page } = await import('@features/institute-site/pages/WebsiteBrandingTheme')
  render(<Page />)
  await screen.findByText('Branding & Theme')
}
const choose = (label, file) => fireEvent.change(screen.getByLabelText(label), { target: { files: [file] } })
const previewLogos = () => within(screen.getByTestId('theme-preview')).queryAllByRole('img', { name: 'Mahesh IT logo' }).map((i) => i.getAttribute('src'))

describe('institute logo on Branding & Theme', () => {
  it('shows the image at once, saves it, then uses the saved URL everywhere (never the blob URL)', async () => {
    let finish
    logo.uploadOrganizationLogo.mockReturnValue(new Promise((r) => { finish = r }))
    const announced = []
    const listen = (e) => announced.push(e.detail.logoUrl)
    window.addEventListener(ORGANIZATION_LOGO_CHANGED, listen)
    await open()
    expect(previewLogos()).toEqual([])
    expect(within(screen.getByTestId('theme-preview')).getAllByText('MI')).toHaveLength(2)

    const file = png()
    choose('Institute logo file', file)
    await waitFor(() => expect(previewLogos()).toEqual(['blob:local-logo', 'blob:local-logo']))   // header + footer
    expect(screen.getByRole('button', { name: 'Uploading…' }).disabled).toBe(true)
    expect(logo.uploadOrganizationLogo).toHaveBeenCalledWith(file)
    expect(announced).toEqual([])

    finish({ logoUrl: SAVED })
    await waitFor(() => expect(previewLogos().every((s) => s.endsWith(SAVED))).toBe(true))
    expect(announced).toEqual([SAVED])
    expect(URL.revokeObjectURL).toHaveBeenCalledWith('blob:local-logo')
    await waitFor(() => expect(extractLogoColors).toHaveBeenCalledWith(expect.stringContaining(SAVED)))
    expect(screen.getByRole('button', { name: 'Replace Logo' })).toBeTruthy()
    expect(screen.getByRole('button', { name: 'Save Draft' }).disabled).toBe(true)   // the theme itself didn't change
    window.removeEventListener(ORGANIZATION_LOGO_CHANGED, listen)
  })

  it('a failed upload shows the reason and goes back to the saved logo', async () => {
    logo.uploadOrganizationLogo.mockRejectedValue({ response: { status: 400, data: { message: 'Only PNG, JPG, JPEG or WebP images are allowed.' } } })
    await open({ logoUrl: '/uploads/organization-logos/15_old.png' })
    choose('Institute logo file', png())
    expect((await screen.findByRole('alert')).textContent).toContain('Only PNG, JPG')
    expect(previewLogos().every((s) => s.endsWith('15_old.png'))).toBe(true)
  })

  it.each([
    ['SVG', () => png('x.svg', 'image/svg+xml'), null, /PNG, JPG or WebP image/],
    ['over 2 MB', () => png('x.png', 'image/png', 2 * 1024 * 1024 + 1), null, /2 MB or smaller/],
    ['too small', () => png(), { w: 20, h: 20 }, /64×64/],
    ['not an image', () => png(), { w: 0, h: 0 }, /couldn't be opened/],
  ])('refuses a file that is %s without uploading', async (_, file, size, message) => {
    if (size) imageSize = size
    await open()
    choose('Institute logo file', file())
    expect((await screen.findByRole('alert')).textContent).toMatch(message)
    expect(logo.uploadOrganizationLogo).not.toHaveBeenCalled()
  })

  it('"Try another image" only reads colours; nothing is uploaded and the logo stays', async () => {
    await open({ logoUrl: SAVED })
    choose('Image to read colours from', png('other.png'))
    expect(await screen.findByText(/Colours from other\.png/)).toBeTruthy()
    expect(logo.uploadOrganizationLogo).not.toHaveBeenCalled()
    expect(previewLogos().every((s) => s.endsWith(SAVED))).toBe(true)
  })

  it('removing goes back to initials', async () => {
    vi.spyOn(window, 'confirm').mockReturnValue(true)
    logo.removeOrganizationLogo.mockResolvedValue({})
    await open({ logoUrl: SAVED })
    fireEvent.click(screen.getByRole('button', { name: 'Remove Logo' }))
    await waitFor(() => expect(previewLogos()).toEqual([]))
    expect(screen.getByRole('button', { name: 'Upload Logo' })).toBeTruthy()
  })
})

describe('logo on the website templates', () => {
  const site = (logoUrl) => toTemplateSite({ organizationId: 15, name: 'Mahesh IT', logoUrl, courses: [], batches: [] })

  it('keeps proportions and falls back to initials when the image fails', () => {
    render(<LogoMark institute={{ name: 'Mahesh IT', logoUrl: SAVED }} />)
    const img = screen.getByRole('img', { name: 'Mahesh IT logo' })
    expect(img.className).toContain('object-contain')
    expect(img.className).toContain('w-auto')
    fireEvent.error(img)
    expect(screen.getByText('MI')).toBeTruthy()
  })

  it.each(Object.keys(WEBSITE_TEMPLATES))('%s shows the logo in the navigation and the footer', async (id) => {
    const { MemoryRouter } = await import('react-router-dom')
    const { Suspense } = await import('react')
    const { Component } = WEBSITE_TEMPLATES[id]
    const { container } = render(<MemoryRouter><Suspense fallback="loading"><Component site={site(SAVED)} links={null} /></Suspense></MemoryRouter>)
    await waitFor(() => expect(container.querySelector('footer')).toBeTruthy(), { timeout: 10000 })
    expect(container.querySelector(`header img[src$="${SAVED}"]`)).toBeTruthy()
    expect(container.querySelector(`footer img[src$="${SAVED}"]`)).toBeTruthy()
  }, 15000)
})
