/* eslint-disable react-refresh/only-export-components */
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";

/*
 * Landing theme: the public pages' own light/dark setting, independent of the portals' theme.
 *
 * - Stored under its own key (kini_landing_theme); light unless the visitor chose dark.
 * - Never touches <html>/<body> classes or the portals' "theme" key. It is applied through a wrapper,
 *   <div data-landing-theme="light|dark">, around the page (LandingThemeScope) and through a matching
 *   container for the landing's popups (landingPortalRoot), so nothing outside the public pages changes.
 * - Tailwind's dark: variant (src/index.css) follows data-landing-theme inside these wrappers, whatever a
 *   portal's own dark mode says.
 */

export const LANDING_THEME_KEY = "kini_landing_theme";

// Public pages that follow the visitor's landing light/dark choice (exact paths; /login is handled by the
// login page itself). Every other public page stays light and hides the switch; portals never see it.
const THEMED_PATHS = new Set([
  "/", "/about", "/programs", "/corporate-training", "/internships", "/placements", "/contact",
  "/upskill-program", "/privacy-policy", "/terms-conditions",
  // Enrollment/checkout pages are outside LandingLayout; they apply the landing theme themselves
  // (features/enrollment/enrollmentTheme.js + LandingThemeBoundary). Listed here for completeness.
  "/enrollment",
]);
const normalizePath = (pathname = "") => (pathname.length > 1 ? pathname.replace(/\/+$/, "") : pathname).toLowerCase();
export const isLandingThemedPath = (pathname) => THEMED_PATHS.has(normalizePath(pathname));
export const isLandingLoginPath = (pathname) => normalizePath(pathname) === "/login";
const PORTAL_ROOT_ID = "kini-landing-portal";

const readStored = () => {
  try {
    return window.localStorage.getItem(LANDING_THEME_KEY) === "dark";
  } catch {
    return false;
  }
};

const ThemeContext = createContext(null);

/**
 * Provides the landing theme. `forcedTheme` ("light") pins a page to one theme and hides the switch
 * (canToggle false) without changing the visitor's saved choice.
 */
export function ThemeProvider({ children, forcedTheme = null }) {
  const [storedDark, setStoredDark] = useState(() => (typeof window === "undefined" ? false : readStored()));
  const isDark = forcedTheme ? forcedTheme === "dark" : storedDark;

  // Same choice on every open tab of the public site.
  useEffect(() => {
    const onStorage = (event) => {
      if (event.key === LANDING_THEME_KEY) setStoredDark(event.newValue === "dark");
    };
    window.addEventListener("storage", onStorage);
    return () => window.removeEventListener("storage", onStorage);
  }, []);

  const setIsDark = useCallback((next) => {
    setStoredDark((current) => {
      const value = typeof next === "function" ? next(current) : next;
      try {
        window.localStorage.setItem(LANDING_THEME_KEY, value ? "dark" : "light");
      } catch {
        // storage unavailable: the choice lasts for this page only
      }
      return value;
    });
  }, []);

  const toggleTheme = useCallback(() => setIsDark((current) => !current), [setIsDark]);

  const value = useMemo(
    () => ({ isDark, setIsDark, toggleTheme, canToggle: !forcedTheme, theme: isDark ? "dark" : "light" }),
    [isDark, setIsDark, toggleTheme, forcedTheme],
  );

  // The landing popups' container (see landingPortalRoot) carries the same theme.
  useEffect(() => {
    const root = document.getElementById(PORTAL_ROOT_ID);
    if (root) root.setAttribute("data-landing-theme", value.theme);
  }, [value.theme]);

  return <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>;
}

/** The themed wrapper around a public page. */
export function LandingThemeScope({ children, className = "" }) {
  const { theme } = useThemeContext();
  return (
    <div data-landing-theme={theme} className={`kini-landing-scope ${className}`.trim()} style={{ colorScheme: theme }}>
      {children}
    </div>
  );
}

/** Provider and wrapper in one, for pages outside LandingLayout (the /login page). */
export function LandingThemeBoundary({ children, forcedTheme = null, className = "" }) {
  return (
    <ThemeProvider forcedTheme={forcedTheme}>
      <LandingThemeScope className={className}>{children}</LandingThemeScope>
    </ThemeProvider>
  );
}

/**
 * Where landing popups render: a container directly in <body> that carries data-landing-theme, so
 * portalled modals keep the landing theme without any class on <html>/<body>.
 */
export function landingPortalRoot() {
  if (typeof document === "undefined") return null;
  let root = document.getElementById(PORTAL_ROOT_ID);
  if (!root) {
    root = document.createElement("div");
    root.id = PORTAL_ROOT_ID;
    root.setAttribute("data-landing-theme", document.querySelector(".kini-landing-scope")?.getAttribute("data-landing-theme") || "light");
    document.body.appendChild(root);
  }
  return root;
}

export function useThemeContext() {
  const value = useContext(ThemeContext);

  if (!value) {
    throw new Error("useThemeContext must be used within ThemeProvider");
  }

  return value;
}

/** The landing theme when inside a landing ThemeProvider, otherwise null. */
export function useOptionalLandingTheme() {
  return useContext(ThemeContext);
}
