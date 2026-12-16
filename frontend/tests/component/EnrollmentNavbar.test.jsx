import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { MemoryRouter, Route, Routes, useLocation } from 'react-router-dom'
import { afterEach, beforeEach, expect, it, vi } from 'vitest'
import { ThemeProvider } from '@shared/context/ThemeContext'

const auth = vi.hoisted(() => ({ user: null }))
vi.mock('@shared/hooks/useAuth', () => ({ useAuth: () => ({ user: auth.user }) }))

const { default: EnrollmentNavbar } = await import('@features/enrollment/components/EnrollmentNavbar')

// The redesigned checkout bar: back, KINI home, the account action and the theme switch (no site menu).
function LoginProbe() {
  const location = useLocation()
  return <p>Login page, return to {location.state?.enrollmentReturnTo}</p>
}
function mount(path = '/enrollment?courseId=5', showBack = true) {
  render(
    <ThemeProvider>
      <MemoryRouter initialEntries={[path]}>
        <Routes>
          <Route path="/enrollment" element={<EnrollmentNavbar showBack={showBack} />} />
          <Route path="/login" element={<LoginProbe />} />
          <Route path="/student/dashboard" element={<p>Student dashboard</p>} />
        </Routes>
      </MemoryRouter>
    </ThemeProvider>,
  )
}
beforeEach(() => { auth.user = null })
afterEach(cleanup)

it('shows the Back button only when asked (pages with a checkout banner have their own)', () => {
  mount('/enrollment?courseId=5', false)
  expect(screen.queryByRole('button', { name: 'Go back' })).not.toBeInTheDocument()
})

it('uses one Home header on enrollment without marking Home active', () => {
  mount()
  expect(screen.getAllByRole('banner')).toHaveLength(1)
  const home = screen.getByRole('link', { name: 'KINI Home' })
  expect(home).toHaveAttribute('href', '/')
  expect(home).not.toHaveAttribute('aria-current')
  expect(screen.getByRole('button', { name: 'Go back' })).toBeInTheDocument()
  const theme = screen.getByRole('button', { name: /Switch to (dark|light) theme/ })
  const before = theme.getAttribute('aria-label')
  fireEvent.click(theme)
  expect(screen.getByRole('button', { name: /Switch to (dark|light) theme/ })).not.toHaveAttribute('aria-label', before)
})

it('sends visitors to sign in with the checkout to return to, and signed-in students to their dashboard', () => {
  mount('/enrollment?courseId=5')
  fireEvent.click(screen.getByRole('link', { name: 'Login' }))
  expect(screen.getByText('Login page, return to /enrollment?courseId=5')).toBeInTheDocument()
  cleanup()

  auth.user = { userId: 41, firstName: 'Asha' }
  mount()
  expect(screen.queryByRole('link', { name: 'Login' })).not.toBeInTheDocument()
  fireEvent.click(screen.getByRole('link', { name: /Asha/ }))
  expect(screen.getByText('Student dashboard')).toBeInTheDocument()
})
