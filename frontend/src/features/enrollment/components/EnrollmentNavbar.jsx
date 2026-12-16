import { Link, useLocation, useNavigate } from 'react-router-dom';
import { ArrowLeft, Lock, LogIn, Moon, Sun, User } from 'lucide-react';
import { useThemeContext } from '@features/enrollment/enrollmentTheme';
import { useAuth } from '@shared/hooks/useAuth';
import { ROUTES } from '@shared/constants/routeConstants';
import kiniLogo from '@/landing/assets/kini-logo.png';

// public/assets/kini-company-logo.svg with the wordmark in white so it reads
// on the navy bar; the orange cap is unchanged. (Kept for other screens that import it.)
export function KiniWordmark({ color = "#FFFFFF", className = "" }) {
  return (
    <svg viewBox="78 4 204 116" className={className} role="img" aria-label="KINI">
      <defs>
        <linearGradient id="kini-cap" x1="0" y1="0" x2="1" y2="0">
          <stop offset="0" stopColor="#ffb51b" />
          <stop offset="1" stopColor="#f45b22" />
        </linearGradient>
      </defs>
      <text x="180" y="113" textAnchor="middle" fill={color} fontFamily="Arial Black, Arial, sans-serif" fontSize="120" fontWeight="900" letterSpacing="-10">kini</text>
      <g fill="url(#kini-cap)">
        <path d="M123 17 140 10h46l17 7-17 7h-46z" />
        <path d="M130 27h65v9h-65z" />
        <path d="M140 36h45v13l-23 10-22-10z" />
        <path d="M186 26h3v38h-3z" />
        <circle cx="193" cy="72" r="8" />
      </g>
    </svg>
  );
}

/**
 * Checkout header, styled like the public site's header (landing navbar): same logo, height, width,
 * colours and button styles, with the Enrollment badge. `showBack` adds a Back button for pages that have
 * no checkout banner (whose own Back button would otherwise be a duplicate).
 */
export default function EnrollmentNavbar({ showBack = false }) {
  const navigate = useNavigate();
  const location = useLocation();
  const { isDark, toggle: toggleTheme } = useThemeContext();
  const { user } = useAuth();

  const userId = user?.userId ?? user?.id ?? null;
  const isSignedIn = userId !== null && userId !== undefined && String(userId).trim() !== "";
  const accountName = String(user?.firstName || user?.fullName || user?.email || "Account").trim();
  const returnTo = `${location.pathname}${location.search}`;

  const handleBack = () => {
    if (typeof window !== "undefined" && window.history.length > 1) navigate(-1);
    else navigate("/programs");
  };

  const pill = isDark
    ? "border-white/25 bg-white/[0.06] text-white hover:border-white/45 hover:bg-white/12"
    : "border-[#CBD5E1] bg-white text-[#133B5D] hover:border-[#133B5D] hover:bg-slate-50";

  return (
    <header
      className={`sticky top-0 z-50 isolate w-full border-b transition-colors duration-200 ${
        isDark
          ? "border-white/12 bg-[#0B2237] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A] shadow-xs"
      }`}
    >
      <div className="mx-auto flex h-[72px] w-full max-w-[1400px] items-center justify-between gap-3 px-4 sm:px-6 lg:px-8">
        <div className="flex min-w-0 items-center gap-2 sm:gap-3">
          {showBack && (
            <button
              type="button"
              onClick={handleBack}
              aria-label="Go back"
              className={`inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-full border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${pill}`}
            >
              <ArrowLeft className="h-4 w-4" aria-hidden="true" />
            </button>
          )}

          <Link
            to="/"
            aria-label="KINI Home"
            className={`inline-flex shrink-0 items-center rounded-lg px-2.5 py-1.5 transition-transform duration-200 hover:scale-[1.02] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
              isDark ? "bg-white shadow-sm" : "bg-transparent"
            }`}
          >
            <img src={kiniLogo} alt="KINI — Learn. Innovate. Lead." width={96} height={34} className="h-8 w-auto object-contain sm:h-9" />
          </Link>

          <span
            className={`hidden items-center gap-1.5 rounded-full border px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-[0.14em] md:inline-flex ${
              isDark ? "border-white/15 bg-white/5 text-slate-200" : "border-[#E2E8F0] bg-white text-[#133B5D]"
            }`}
          >
            <Lock className="h-3 w-3 text-[#F39924]" aria-hidden="true" />
            <span>Enrollment</span>
          </span>
        </div>

        <div className="flex shrink-0 items-center gap-2 sm:gap-2.5">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label={isDark ? "Switch to light theme" : "Switch to dark theme"}
            className={`inline-flex h-10 w-10 items-center justify-center rounded-full border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
              isDark
                ? "border-white/15 bg-white/[0.06] text-white/85 hover:bg-white/12 hover:text-white"
                : "border-[#E2E8F0] bg-white text-[#133B5D] hover:bg-slate-50"
            }`}
          >
            {isDark ? <Sun className="h-4 w-4" aria-hidden="true" /> : <Moon className="h-4 w-4" aria-hidden="true" />}
          </button>

          {isSignedIn ? (
            <Link
              to={ROUTES.STUDENT?.DASHBOARD || "/student/dashboard"}
              className={`inline-flex h-10 items-center gap-2 rounded-full border px-4 text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:px-5 ${pill}`}
            >
              <User className="h-4 w-4" aria-hidden="true" />
              <span className="max-w-[110px] truncate">{accountName}</span>
            </Link>
          ) : (
            <Link
              to={ROUTES.AUTH.LOGIN}
              state={{ enrollmentReturnTo: returnTo }}
              className={`inline-flex h-10 items-center gap-2 rounded-full border px-4 text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:px-5 ${pill}`}
            >
              <LogIn className="h-4 w-4" aria-hidden="true" />
              Login
            </Link>
          )}
        </div>
      </div>
    </header>
  );
}
