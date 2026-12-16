import { Suspense, useEffect, useLayoutEffect, useRef } from "react";
import { Outlet, useLocation } from "react-router-dom";
import Lenis from "lenis";
import { isLandingThemedPath, LandingThemeScope, ThemeProvider } from "@landing-shared/context/ThemeContext";
import { ModalProvider } from "@landing-shared/context/ModalProvider";
import SupportDock from "@landing-shared/components/SupportDock";
import LoadingScreen from "@landing-shared/components/LoadingScreen";

// Layout route for the public landing pages. Provides the landing's own
// ThemeProvider and ModalProvider and scopes the landing CSS by putting
// `kini-landing` on <body> (so the modals' portals are inside it too).
export default function LandingLayout() {
  const { pathname, hash } = useLocation();
  const lenisRef = useRef(null);

  useLayoutEffect(() => {
    document.body.classList.add("kini-landing");
    return () => document.body.classList.remove("kini-landing");
  }, []);

  // Single managed Lenis smooth-scroll instance using a balanced lerp profile
  // for crisp wheel/trackpad responsiveness without sluggish inertia.
  useEffect(() => {
    const mediaQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
    if (mediaQuery.matches) return undefined;

    const lenis = new Lenis({
      lerp: 0.11,
      wheelMultiplier: 1,
      smoothWheel: true,
      syncTouch: false,
      autoRaf: false,
    });
    lenisRef.current = lenis;

    let rafId = 0;
    let isPaused = false;
    const raf = (time) => {
      const shouldPause =
        document.body.style.overflow === "hidden" ||
        document.documentElement.style.overflow === "hidden";
      if (shouldPause && !isPaused) {
        lenis.stop();
        isPaused = true;
      } else if (!shouldPause && isPaused) {
        lenis.start();
        lenis.resize();
        isPaused = false;
      }
      if (!isPaused) {
        lenis.raf(time);
      }
      rafId = window.requestAnimationFrame(raf);
    };
    rafId = window.requestAnimationFrame(raf);

    const onMotionChange = (e) => {
      if (e.matches) {
        window.cancelAnimationFrame(rafId);
        lenis.destroy();
        lenisRef.current = null;
      }
    };
    mediaQuery.addEventListener("change", onMotionChange);

    return () => {
      mediaQuery.removeEventListener("change", onMotionChange);
      window.cancelAnimationFrame(rafId);
      lenis.destroy();
      lenisRef.current = null;
    };
  }, []);

  // Reset scroll or jump cleanly below sticky Navbar on route/hash navigation.
  useEffect(() => {
    const lenis = lenisRef.current;
    if (hash) {
      const target = document.getElementById(hash.slice(1));
      if (target) {
        if (lenis) {
          lenis.scrollTo(target, { offset: -84 });
        } else {
          target.scrollIntoView({ behavior: "auto", block: "start" });
        }
        return;
      }
    }
    if (lenis) {
      lenis.scrollTo(0, { immediate: true });
    }
  }, [pathname, hash]);

  return (
    <ThemeProvider forcedTheme={isLandingThemedPath(pathname) ? null : "light"}>
      <LandingThemeScope>
      {/* Hides the index.html preloader once this first landing page is ready (first load / refresh only). */}
      <LoadingScreen />
      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-[100] focus:rounded-full focus:bg-[#F39924] focus:px-4 focus:py-2 focus:text-sm focus:font-semibold focus:text-[#071A2B] focus:shadow-lg"
      >
        Skip to main content
      </a>
      <ModalProvider>
        <Suspense
          fallback={
            <div className="flex min-h-screen items-center justify-center bg-[#071A2B] text-white">
              Loading...
            </div>
          }
        >
          <Outlet />
        </Suspense>
        <SupportDock />
      </ModalProvider>
      </LandingThemeScope>
    </ThemeProvider>
  );
}
