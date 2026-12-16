import { Suspense, lazy, useState, useCallback, useEffect, useRef } from "react";
import { useAuth } from "@shared/hooks/useAuth";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import Hero from "../components/Hero";
import TrustedCompanies from "../components/TrustedCompanies";

const EcosystemBento = lazy(() => import("../components/EcosystemBento"));
const FeaturedCourses = lazy(() => import("../components/FeaturedCourses"));
const TaglineReveal = lazy(() => import("../components/TaglineReveal"));
const CareerRoadmapGenerator = lazy(() => import("../components/Careerroadmapgenerator"));
const StudentJourney = lazy(() => import("../components/StudentJourney"));
const PlatformPreview = lazy(() => import("../components/PlatformPreview"));
const OutcomesImpact = lazy(() => import("../components/OutcomesImpact"));
const HomeFAQ = lazy(() => import("../components/HomeFAQ"));
const CTA = lazy(() => import("../components/CTA"));
const Footer = lazy(() => import("@landing-shared/components/Footer"));
const EnquiryWidget = lazy(() => import("./EnquiryWidget"));

// The Career Advisory popup opens by itself once per browser tab, 10 seconds after a visitor lands here.
const AUTO_ENQUIRY_DELAY_MS = 10000;
const AUTO_ENQUIRY_KEY = "kini:career-advisory-auto-shown";
const readAutoShown = () => {
  try { return window.sessionStorage.getItem(AUTO_ENQUIRY_KEY) === "1"; } catch { return false; }
};
const markAutoShown = () => {
  try { window.sessionStorage.setItem(AUTO_ENQUIRY_KEY, "1"); } catch { /* storage unavailable: show at most once per visit */ }
};

function Home() {
  const [isEnquiryOpen, setIsEnquiryOpen] = useState(false);
  // Mounted from the first opening on, so closing can play its exit animation.
  const [enquiryMounted, setEnquiryMounted] = useState(false);
  const { isAuthenticated, loading: authLoading } = useAuth();
  // Read when the timer fires, so the 10 s count starts at mount instead of after the sign-in check.
  const authRef = useRef({ isAuthenticated, authLoading });
  useEffect(() => {
    authRef.current = { isAuthenticated, authLoading };
  }, [isAuthenticated, authLoading]);

  const handleOpenEnquiry = useCallback(() => {
    markAutoShown(); // a visitor who opened it themselves isn't interrupted by it again
    setEnquiryMounted(true);
    setIsEnquiryOpen(true);
  }, []);
  const handleCloseEnquiry = useCallback(() => setIsEnquiryOpen(false), []);

  // One timer per visit of this page, started once the page is visible: when the preloader has gone (first
  // load / refresh), otherwise when the page mounts. Cleared when the visitor leaves the page.
  // Signed-in users and tabs that already saw it don't get it.
  useEffect(() => {
    if (readAutoShown()) return undefined;
    let preload = 0;
    let timer = 0;
    const start = () => {
      // Shortly before it is due, put the (still closed) popup on the page so its code is loaded and React
      // doesn't hold it back while loading: at 10 s it only has to open.
      preload = window.setTimeout(() => {
        if (!authRef.current.isAuthenticated) setEnquiryMounted(true);
      }, AUTO_ENQUIRY_DELAY_MS - 2000);
      timer = window.setTimeout(() => {
        const auth = authRef.current;
        if (readAutoShown() || auth.isAuthenticated || auth.authLoading) return;
        // Don't stack it on top of another open dialog (sign-up, chat panel...).
        if (document.querySelector('[role="dialog"][aria-modal="true"]')) return;
        markAutoShown();
        setEnquiryMounted(true);
        setIsEnquiryOpen(true);
      }, AUTO_ENQUIRY_DELAY_MS);
    };
    const preloader = window.kiniPreloader;
    const waiting = preloader && !preloader.isDone();
    if (waiting) window.addEventListener("kini:preloader-done", start, { once: true });
    else start();
    return () => {
      window.removeEventListener("kini:preloader-done", start);
      window.clearTimeout(preload);
      window.clearTimeout(timer);
    };
  }, []);

  return (
    <>
      <Seo
        title="Corporate Training, Internships & Placement Assistance"
        description="Master industry skills with live training, real-world projects, expert mentorship and placement assistance. Kini Edx Hub is a future-ready corporate training platform."
        path="/"
      />
      <Navbar />

      <div className="relative z-10">
        <main id="main-content">
          {/* 02. Interactive Hero */}
          <Hero onOpenEnquiry={handleOpenEnquiry} />

          {/* 03. Trusted Companies Logo Marquee */}
          <TrustedCompanies />

          <Suspense fallback={null}>
            {/* 04. Asymmetric KINI Ecosystem Bento */}
            <EcosystemBento />

            {/* 05. Live Program Explorer */}
            <FeaturedCourses limit={6} />

            {/* 06. Immersive Tagline Reveal */}
            <TaglineReveal />

            {/* 07. Interactive Career Roadmap Lab */}
            <CareerRoadmapGenerator />

            {/* 08. Student Learning Journey */}
            <StudentJourney />

            {/* 09. Experience the KINI Platform */}
            <PlatformPreview />

            {/* 10. Outcomes & Career Focus */}
            <OutcomesImpact />

            {/* 11. Frequently Asked Questions */}
            <HomeFAQ />

            {/* 12. Final Conversion Band */}
            <CTA onOpenEnquiry={handleOpenEnquiry} />
          </Suspense>
        </main>

        {/* 12. Premium Footer */}
        <Suspense fallback={null}>
          <Footer compact />
        </Suspense>
      </div>

      {enquiryMounted && (
        <Suspense fallback={null}>
          <EnquiryWidget isOpen={isEnquiryOpen} onClose={handleCloseEnquiry} />
        </Suspense>
      )}
    </>
  );
}

export default Home;
