import { useCallback, useEffect, useRef, useState } from "react";
import { NavLink, Link } from "react-router-dom";
import { motion, useReducedMotion, useScroll, useSpring } from "framer-motion";
import { ChevronDown, LogIn, Menu, Moon, Sun, UserPlus, X } from "lucide-react";
import { ROUTES } from "@landing-shared/constants/routeConstants";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { useOptionalEnrollment } from "@landing-shared/context/ModalProvider";
import useFocusTrap from "./useFocusTrap";
import kiniLogo from "../../../assets/kini-logo.png";

const navItems = [
  { label: "Home", to: ROUTES.PUBLIC.HOME },
  { label: "About Us", to: ROUTES.PUBLIC.ABOUT },
  {
    label: "Programs",
    to: ROUTES.PUBLIC.PROGRAMS,
    children: [
      { label: "Corporate Training", to: ROUTES.PUBLIC.CORPORATE_TRAINING },
      { label: "Internships", to: ROUTES.PUBLIC.INTERNSHIPS },
      { label: "Placements", to: ROUTES.PUBLIC.PLACEMENTS },
    ],
  },
  { label: "Contact Us", to: ROUTES.PUBLIC.CONTACT },
];

function NavDropdown({ label, to, children, linkClass, isDark, shouldReduceMotion }) {
  const [open, setOpen] = useState(false);
  const closeTimerRef = useRef(null);
  const wrapperRef = useRef(null);
  const hoverOpenedAtRef = useRef(0);
  const submenuId = "desktop-programs-submenu";

  const openNow = useCallback(() => {
    if (closeTimerRef.current) {
      clearTimeout(closeTimerRef.current);
      closeTimerRef.current = null;
    }
    setOpen((prev) => {
      if (!prev) hoverOpenedAtRef.current = Date.now();
      return true;
    });
  }, []);

  const closeSoon = useCallback(() => {
    closeTimerRef.current = window.setTimeout(() => setOpen(false), 150);
  }, []);

  useEffect(() => {
    if (!open) return undefined;

    const handleClickOutside = (e) => {
      if (wrapperRef.current && !wrapperRef.current.contains(e.target)) {
        setOpen(false);
      }
    };
    const handleKeyDown = (e) => {
      if (e.key === "Escape") setOpen(false);
    };

    document.addEventListener("mousedown", handleClickOutside);
    window.addEventListener("keydown", handleKeyDown);
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
      window.removeEventListener("keydown", handleKeyDown);
    };
  }, [open]);

  useEffect(
    () => () => {
      if (closeTimerRef.current) clearTimeout(closeTimerRef.current);
    },
    [],
  );

  return (
    <div
      ref={wrapperRef}
      className="relative flex items-center"
      onMouseEnter={openNow}
      onMouseLeave={closeSoon}
      onBlur={(e) => {
        if (!e.currentTarget.contains(e.relatedTarget)) {
          setOpen(false);
        }
      }}
    >
      <NavLink to={to} className={linkClass} onClick={() => setOpen(false)}>
        {({ isActive }) => (
          <>
            {label}
            {isActive && (
              <motion.span
                layoutId={shouldReduceMotion ? undefined : "kini-navbar-active"}
                transition={{ type: "spring", stiffness: 380, damping: 32 }}
                className="absolute bottom-0 left-1/2 h-[2px] w-[55%] -translate-x-1/2 rounded-full bg-[#F39924]"
              />
            )}
          </>
        )}
      </NavLink>

      <button
        type="button"
        aria-expanded={open}
        aria-controls={submenuId}
        aria-label={`${open ? "Close" : "Open"} ${label} submenu`}
        onClick={() => {
          if (open && Date.now() - hoverOpenedAtRef.current < 300) {
            hoverOpenedAtRef.current = 0;
            return;
          }
          setOpen((v) => !v);
        }}
        className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-md transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
          isDark
            ? "text-white/75 hover:bg-white/10 hover:text-white"
            : "text-[#475569] hover:bg-slate-100 hover:text-[#0F172A]"
        }`}
      >
        <ChevronDown
          className={`h-3.5 w-3.5 transition-transform duration-200 ${open ? "rotate-180" : ""}`}
          aria-hidden="true"
        />
      </button>

      <div
        id={submenuId}
        aria-hidden={!open}
        className={`absolute left-0 top-full z-40 w-56 origin-top overflow-hidden rounded-xl border shadow-xl transition-all duration-200 ${
          isDark ? "border-white/15 bg-[#0B2237]" : "border-[#E2E8F0] bg-white"
        } ${
          open ? "visible mt-2 max-h-80 opacity-100" : "invisible pointer-events-none mt-0 max-h-0 opacity-0"
        }`}
      >
        <div className="py-1.5">
          {children.map((child) => (
            <NavLink
              key={child.to}
              to={child.to}
              tabIndex={open ? undefined : -1}
              onClick={() => setOpen(false)}
              className={({ isActive }) =>
                `block px-4 py-2.5 text-sm transition-colors ${
                  isActive
                    ? isDark
                      ? "bg-white/10 font-medium text-[#F39924]"
                      : "bg-[#FAF9F6] font-semibold text-[#B6630F]"
                    : isDark
                      ? "text-white/85 hover:bg-white/10 hover:text-white"
                      : "text-[#0F172A] hover:bg-[#FAF9F6] hover:text-[#133B5D]"
                }`
              }
            >
              {child.label}
            </NavLink>
          ))}
        </div>
      </div>
    </div>
  );
}

export default function Navbar() {
  const [menuOpen, setMenuOpen] = useState(false);
  // Register opens the shared "Apply for a Program" popup on the page (no navigation). Outside the public
  // pages' ModalProvider it falls back to the registration page.
  const openApplication = useOptionalEnrollment()?.openApplication;
  const [mobileProgramsOpen, setMobileProgramsOpen] = useState(false);

  const menuButtonRef = useRef(null);
  const wasMenuOpenRef = useRef(false);
  const drawerTrapRef = useFocusTrap(menuOpen);

  const { isDark, toggleTheme, canToggle } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const { scrollYProgress } = useScroll();
  const scaleX = useSpring(scrollYProgress, { stiffness: 260, damping: 32, restDelta: 0.001 });

  const closeMenu = useCallback(() => {
    setMenuOpen(false);
    setMobileProgramsOpen(false);
  }, []);

  useEffect(() => {
    if (wasMenuOpenRef.current && !menuOpen) {
      menuButtonRef.current?.focus();
    }
    wasMenuOpenRef.current = menuOpen;
  }, [menuOpen]);

  useEffect(() => {
    if (!menuOpen) return undefined;
    const handleKey = (event) => {
      if (event.key === "Escape") closeMenu();
    };
    window.addEventListener("keydown", handleKey);
    return () => window.removeEventListener("keydown", handleKey);
  }, [menuOpen, closeMenu]);

  const linkClass = ({ isActive }) =>
    [
      "relative whitespace-nowrap px-3 py-2",
      "text-sm font-medium",
      "transition-colors duration-200",
      isDark
        ? isActive
          ? "text-white"
          : "text-white/80 hover:text-white"
        : isActive
          ? "font-semibold text-[#133B5D]"
          : "text-[#475569] hover:text-[#0F172A]",
    ].join(" ");

  return (
    <header
      className={`sticky top-0 z-50 isolate w-full border-b transition-colors duration-200 [transform:translateZ(0)] ${
        isDark
          ? "border-white/12 bg-[#0B2237] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A] shadow-xs"
      }`}
    >
      <div className="mx-auto flex h-[72px] w-full max-w-[1400px] items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
        <Link
          to={ROUTES.PUBLIC.HOME}
          aria-label="KINI — Learn. Innovate. Lead."
          className={`inline-flex shrink-0 items-center rounded-lg px-2.5 py-1.5 transition-transform duration-200 hover:scale-[1.02] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
            isDark ? "bg-white shadow-sm" : "bg-transparent"
          }`}
        >
          <img
            src={kiniLogo}
            alt="KINI — Learn. Innovate. Lead."
            width={96}
            height={34}
            className="h-8 w-auto object-contain sm:h-9"
          />
        </Link>

        <nav className="hidden items-center gap-1 lg:flex xl:gap-2" aria-label="Primary">
          {navItems.map((item) =>
            item.children ? (
              <NavDropdown
                key={item.to}
                label={item.label}
                to={item.to}
                children={item.children}
                linkClass={linkClass}
                isDark={isDark}
                shouldReduceMotion={shouldReduceMotion}
              />
            ) : (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === ROUTES.PUBLIC.HOME}
                className={linkClass}
              >
                {({ isActive }) => (
                  <>
                    {item.label}
                    {isActive && (
                      <motion.span
                        layoutId={shouldReduceMotion ? undefined : "kini-navbar-active"}
                        transition={{ type: "spring", stiffness: 380, damping: 32 }}
                        className="absolute bottom-0 left-1/2 h-[2px] w-[55%] -translate-x-1/2 rounded-full bg-[#F39924]"
                      />
                    )}
                  </>
                )}
              </NavLink>
            ),
          )}
        </nav>

        <div className="hidden shrink-0 items-center gap-2.5 lg:flex">
          {canToggle && <button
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
          </button>}

          <Link
            to={ROUTES.AUTH.LOGIN}
            className={`inline-flex h-10 items-center gap-2 rounded-full border px-5 text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
              isDark
                ? "border-white/25 bg-white/[0.06] text-white hover:border-white/45 hover:bg-white/12"
                : "border-[#CBD5E1] bg-white text-[#133B5D] hover:border-[#133B5D] hover:bg-slate-50"
            }`}
          >
            <LogIn className="h-4 w-4" aria-hidden="true" />
            Login
          </Link>

          {openApplication ? (
            <button
              type="button"
              onClick={() => openApplication()}
              aria-haspopup="dialog"
              className="inline-flex h-10 items-center gap-2 rounded-full bg-[#F39924] px-5 text-sm font-semibold text-[#071A2B] transition-all duration-200 hover:bg-[#fbb454] active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#133B5D]"
            >
              <UserPlus className="h-4 w-4" aria-hidden="true" />
              Register
            </button>
          ) : (
            <Link
              to="/register"
              className="inline-flex h-10 items-center gap-2 rounded-full bg-[#F39924] px-5 text-sm font-semibold text-[#071A2B] transition-all duration-200 hover:bg-[#fbb454] active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#133B5D]"
            >
              <UserPlus className="h-4 w-4" aria-hidden="true" />
              Register
            </Link>
          )}
        </div>

        <div className="flex shrink-0 items-center gap-2 lg:hidden">
          {canToggle && <button
            type="button"
            onClick={toggleTheme}
            aria-label={isDark ? "Switch to light theme" : "Switch to dark theme"}
            className={`flex h-11 w-11 items-center justify-center rounded-full border transition-colors ${
              isDark
                ? "border-white/15 bg-white/[0.06] text-white/85 hover:bg-white/12 hover:text-white"
                : "border-[#E2E8F0] bg-white text-[#133B5D] hover:bg-slate-50"
            }`}
          >
            {isDark ? <Sun className="h-4 w-4" aria-hidden="true" /> : <Moon className="h-4 w-4" aria-hidden="true" />}
          </button>}

          <button
            ref={menuButtonRef}
            type="button"
            onClick={() => setMenuOpen((v) => !v)}
            aria-expanded={menuOpen}
            aria-label={menuOpen ? "Close menu" : "Open menu"}
            className={`flex h-11 w-11 items-center justify-center rounded-full border transition-colors ${
              isDark
                ? "border-white/15 bg-white/[0.06] text-white hover:bg-white/12"
                : "border-[#E2E8F0] bg-white text-[#133B5D] hover:bg-slate-50"
            }`}
          >
            {menuOpen ? <X className="h-5 w-5" aria-hidden="true" /> : <Menu className="h-5 w-5" aria-hidden="true" />}
          </button>
        </div>
      </div>

      {/* Scroll progress hairline */}
      {!shouldReduceMotion && (
        <motion.div
          aria-hidden="true"
          style={{ scaleX }}
          className="h-[2px] w-full origin-left bg-[#F39924]"
        />
      )}

      {/* Mobile Drawer */}
      <div
        ref={drawerTrapRef}
        className={`lg:hidden border-t transition-all duration-200 ${
          isDark ? "border-white/10 bg-[#071A2B]" : "border-[#E2E8F0] bg-[#FAF9F6]"
        } ${
          menuOpen ? "max-h-[85vh] overflow-y-auto opacity-100" : "max-h-0 overflow-hidden opacity-0"
        }`}
      >
        <nav className="flex flex-col gap-1 px-4 py-4" aria-label="Mobile">
          {navItems.map((item) =>
            item.children ? (
              <div key={item.to} className="flex flex-col">
                <div className="flex items-center justify-between">
                  <NavLink to={item.to} className={linkClass} onClick={closeMenu}>
                    {item.label}
                  </NavLink>
                  <button
                    type="button"
                    aria-expanded={mobileProgramsOpen}
                    aria-controls="mobile-programs-submenu"
                    aria-label="Toggle Programs submenu"
                    onClick={() => setMobileProgramsOpen((v) => !v)}
                    className={`flex h-[44px] w-[44px] min-h-[44px] min-w-[44px] items-center justify-center rounded-lg ${
                      isDark ? "text-white/80 hover:bg-white/10" : "text-[#133B5D] hover:bg-slate-100"
                    }`}
                  >
                    <ChevronDown
                      className={`h-4 w-4 transition-transform duration-200 ${mobileProgramsOpen ? "rotate-180" : ""}`}
                      aria-hidden="true"
                    />
                  </button>
                </div>
                {mobileProgramsOpen && (
                  <div
                    id="mobile-programs-submenu"
                    className={`ml-3 flex flex-col gap-0.5 border-l pl-3 ${isDark ? "border-white/15" : "border-[#E2E8F0]"}`}
                  >
                    {item.children.map((child) => (
                      <NavLink
                        key={child.to}
                        to={child.to}
                        onClick={closeMenu}
                        className={`py-2 text-sm ${
                          isDark ? "text-white/80 hover:text-white" : "text-[#475569] hover:text-[#0F172A]"
                        }`}
                      >
                        {child.label}
                      </NavLink>
                    ))}
                  </div>
                )}
              </div>
            ) : (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === ROUTES.PUBLIC.HOME}
                className={linkClass}
                onClick={closeMenu}
              >
                {item.label}
              </NavLink>
            ),
          )}

          <div className={`mt-3 grid grid-cols-2 gap-2.5 border-t pt-4 ${isDark ? "border-white/10" : "border-[#E2E8F0]"}`}>
            <Link
              to={ROUTES.AUTH.LOGIN}
              onClick={closeMenu}
              className={`flex h-11 items-center justify-center gap-2 rounded-full border text-sm font-semibold transition-colors ${
                isDark
                  ? "border-white/25 bg-white/[0.06] text-white hover:bg-white/12"
                  : "border-[#CBD5E1] bg-white text-[#133B5D] hover:bg-slate-50"
              }`}
            >
              <LogIn className="h-4 w-4" aria-hidden="true" />
              Login
            </Link>
            {openApplication ? (
              <button
                type="button"
                onClick={() => {
                  closeMenu();
                  // Open once the menu has closed, so the popup takes the focus.
                  window.requestAnimationFrame(() => openApplication());
                }}
                aria-haspopup="dialog"
                className="flex h-11 items-center justify-center gap-2 rounded-full bg-[#F39924] text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454]"
              >
                <UserPlus className="h-4 w-4" aria-hidden="true" />
                Register
              </button>
            ) : (
              <Link
                to="/register"
                onClick={closeMenu}
                className="flex h-11 items-center justify-center gap-2 rounded-full bg-[#F39924] text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454]"
              >
                <UserPlus className="h-4 w-4" aria-hidden="true" />
                Register
              </Link>
            )}
          </div>
        </nav>
      </div>
    </header>
  );
}
