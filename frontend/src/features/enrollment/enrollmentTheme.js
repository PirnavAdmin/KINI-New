import { useOptionalLandingTheme } from "@landing-shared/context/ThemeContext";
import { useThemeContext as usePortalTheme } from "@shared/context/ThemeContext";

/**
 * Theme for the public enrollment and checkout pages: the public site's own light/dark setting
 * (kini_landing_theme), so a visitor keeps the theme they chose on the landing pages. Same shape as the
 * portals' theme ({ isDark, toggle }). Outside the landing theme wrapper (e.g. in isolated tests) it falls
 * back to the app theme. Presentation only.
 */
export function useThemeContext() {
  const landing = useOptionalLandingTheme();
  const portal = usePortalTheme();
  if (!landing) return portal;
  return { isDark: landing.isDark, toggle: landing.toggleTheme };
}
