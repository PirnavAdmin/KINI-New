import { Suspense, lazy, useCallback, useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  ArrowRight,
  Award,
  Briefcase,
  BriefcaseBusiness,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  ClipboardList,
  FileText,
  Handshake,
  MessageSquare,
  MessagesSquare,
  MonitorPlay,
  Pause,
  Play,
  Target,
  Users,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const Footer = lazy(() => import("@landing-shared/components/Footer"));
const EnquiryWidget = lazy(() => import("../pages/EnquiryWidget"));

const EASE = [0.22, 1, 0.36, 1];
const SLIDE_INTERVAL_MS = 6500;

const HERO_SLIDES = [
  {
    id: "opportunities",
    lead: "From Learning to a",
    accent: "Rewarding Career.",
    description:
      "End-to-end placement support that helps you get career-ready, crack interviews, and land the right opportunities.",
    bgImage: "/assets/placements/placement-hero-1.jpg",
  },
  {
    id: "preparation",
    lead: "Your Skills.",
    accent: "Your Opportunity.",
    description:
      "Structured resume building, mock interviews, technical preparation, and direct employer interactions.",
    bgImage:
      "https://images.unsplash.com/photo-1531482615713-2afd69097998?w=1200&auto=format&fit=crop&q=80",
  },
  {
    id: "readiness",
    lead: "Career-Ready.",
    accent: "Interview-Confident.",
    description:
      "Guided transition from live cohort training and real-world projects into relevant hiring drives.",
    bgImage:
      "https://images.unsplash.com/photo-1521737711867-e3b97375f902?w=1600&auto=format&fit=crop&q=80",
  },
];

// Preserved from existing Placementspage.jsx; flagged for business-team verification.
const PLACEMENT_STATS = [
  { icon: FileText, value: "95%+", label: "Placement Assistance" },
  { icon: Briefcase, value: "50+", label: "Hiring Partners" },
  { icon: Users, value: "2200+", label: "Students Placed" },
];

const SUPPORT_HIGHLIGHTS = [
  "Skill, resume, and portfolio readiness review",
  "Profile and role matching aligned to specialization",
  "Mock interviews, technical practice, and communication prep",
  "Campus hiring drives and partner company interactions",
];

const PROCESS_STEPS = [
  {
    id: "readiness",
    icon: ClipboardList,
    title: "Career Readiness",
    detail: "Review skills, resume, portfolio, projects and overall readiness.",
  },
  {
    id: "matching",
    icon: Users,
    title: "Profile & Role Matching",
    detail: "Identify suitable opportunities based on skills, specialization and career direction.",
  },
  {
    id: "preparation",
    icon: Target,
    title: "Interview Preparation",
    detail: "Prepare through mocks, technical practice, aptitude support and communication.",
  },
  {
    id: "support",
    icon: Briefcase,
    title: "Interview & Opportunity Support",
    detail: "Support through relevant hiring drives, interviews and employer interactions.",
  },
  {
    id: "followup",
    icon: Award,
    title: "Offer & Career Follow-up",
    detail: "Guidance on offer discussions, onboarding and early-career questions.",
  },
];

const PREPARATION_SERVICES = [
  {
    id: "guidance",
    icon: Target,
    title: "Career Guidance",
    detail:
      "One-on-one guidance to map your strengths, interests and training outcomes to the right career path.",
  },
  {
    id: "resume",
    icon: FileText,
    title: "Resume Building",
    detail:
      "Structured resume reviews focused on clarity, role relevance, measurable impact and recruiter readability.",
  },
  {
    id: "mocks",
    icon: MonitorPlay,
    title: "Mock Interviews",
    detail:
      "Practice interviews with structured feedback on technical answers, communication and confidence.",
  },
  {
    id: "technical",
    icon: BriefcaseBusiness,
    title: "Technical Interview Preparation",
    detail:
      "Role-focused preparation covering technical concepts, problem solving, projects and interview scenarios.",
  },
  {
    id: "communication",
    icon: MessagesSquare,
    title: "Communication & Soft Skills",
    detail:
      "Practical preparation for group discussions, presentations, stakeholder communication and interviews.",
  },
  {
    id: "industry",
    icon: Handshake,
    title: "Industry Connect",
    detail:
      "Industry interactions, hiring opportunities and employer connections through our corporate network.",
  },
];

const JOB_OPPORTUNITY_POINTS = [
  "Campus Hiring Drives",
  "Partner Company Openings",
  "Internship to Full-time",
  "Multi-domain Opportunities",
];

const CAREER_SUPPORT_POINTS = [
  "Resume & Portfolio Guidance",
  "Technical & Aptitude Preparation",
  "Mock Interview Practice",
  "Communication & Soft Skills",
  "Career Guidance & Role Mapping",
];

const heroSlideVariants = {
  enter: ({ direction, reduceMotion }) =>
    reduceMotion
      ? { opacity: 0 }
      : { x: direction > 0 ? "100%" : "-100%", scale: 1.03, opacity: 0.45 },
  center: { x: "0%", scale: 1, opacity: 1 },
  exit: ({ direction, reduceMotion }) =>
    reduceMotion
      ? { opacity: 0 }
      : { x: direction > 0 ? "-28%" : "28%", opacity: 0 },
};

function PhotoWithFallback({ src, alt, className = "", loading = "lazy" }) {
  const [failed, setFailed] = useState(false);

  if (failed || !src) {
    return (
      <div
        aria-hidden="true"
        className={`flex items-center justify-center bg-gradient-to-br from-[#133B5D] to-[#071A2B] ${className}`}
      />
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      loading={loading}
      onError={() => setFailed(true)}
      className={className}
    />
  );
}

export default function Placementspage() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  const [[activeSlideIdx, slideDirection], setSlideState] = useState([0, 1]);
  const [isUserPaused, setIsUserPaused] = useState(false);
  const [isInViewport, setIsInViewport] = useState(true);
  const [isTabHidden, setIsTabHidden] = useState(
    typeof document !== "undefined" ? document.hidden : false
  );
  const [isInteracting, setIsInteracting] = useState(false);
  const [isEnquiryOpen, setIsEnquiryOpen] = useState(false);

  const [selectedStepIdx, setSelectedStepIdx] = useState(0);
  const [selectedServiceIdx, setSelectedServiceIdx] = useState(0);

  const heroRef = useRef(null);
  const touchStartRef = useRef(null);
  const stepRefs = useRef([]);
  const serviceRefs = useRef([]);

  const activeSlide = HERO_SLIDES[activeSlideIdx] || HERO_SLIDES[0];
  const activeStep = PROCESS_STEPS[selectedStepIdx];
  const activeService = PREPARATION_SERVICES[selectedServiceIdx];

  // Preload next hero slide image selectively
  useEffect(() => {
    const nextIdx = (activeSlideIdx + 1) % HERO_SLIDES.length;
    const nextSrc = HERO_SLIDES[nextIdx]?.bgImage;
    if (nextSrc) {
      const img = new Image();
      img.src = nextSrc;
    }
  }, [activeSlideIdx]);

  // Pause hero auto-rotation when outside viewport
  useEffect(() => {
    const node = heroRef.current;
    if (!node || typeof IntersectionObserver === "undefined") return undefined;
    const observer = new IntersectionObserver(
      ([entry]) => setIsInViewport(entry.isIntersecting),
      { threshold: 0.25 }
    );
    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  // Pause hero auto-rotation when browser tab is hidden
  useEffect(() => {
    const onVisibility = () => setIsTabHidden(document.hidden);
    document.addEventListener("visibilitychange", onVisibility);
    return () => document.removeEventListener("visibilitychange", onVisibility);
  }, []);

  const isAutoPlaying =
    !shouldReduceMotion &&
    !isUserPaused &&
    isInViewport &&
    !isTabHidden &&
    !isInteracting &&
    !isEnquiryOpen;

  useEffect(() => {
    if (!isAutoPlaying) return undefined;
    const timer = window.setInterval(() => {
      setSlideState(([prev]) => [(prev + 1) % HERO_SLIDES.length, 1]);
    }, SLIDE_INTERVAL_MS);
    return () => window.clearInterval(timer);
  }, [isAutoPlaying, activeSlideIdx]);

  const goToSlide = useCallback((targetIdx, explicitDir) => {
    setSlideState(([prev]) => {
      const total = HERO_SLIDES.length;
      const normalized = ((targetIdx % total) + total) % total;
      if (normalized === prev) return [prev, explicitDir ?? 1];
      let dir = explicitDir;
      if (dir === undefined) {
        if (prev === total - 1 && normalized === 0) dir = 1;
        else if (prev === 0 && normalized === total - 1) dir = -1;
        else dir = normalized > prev ? 1 : -1;
      }
      return [normalized, dir];
    });
  }, []);

  const handleTouchStart = useCallback((event) => {
    const touch = event.touches?.[0];
    if (!touch) return;
    touchStartRef.current = { x: touch.clientX, y: touch.clientY };
  }, []);

  const handleTouchEnd = useCallback(
    (event) => {
      const start = touchStartRef.current;
      touchStartRef.current = null;
      const touch = event.changedTouches?.[0];
      if (!start || !touch) return;
      const dx = touch.clientX - start.x;
      const dy = touch.clientY - start.y;
      if (Math.abs(dx) > 48 && Math.abs(dx) > Math.abs(dy) * 1.2) {
        goToSlide(activeSlideIdx + (dx < 0 ? 1 : -1), dx < 0 ? 1 : -1);
      }
    },
    [activeSlideIdx, goToSlide]
  );

  const handleTabKeyDown = useCallback((event, index, length, setIndex, refs) => {
    let next = null;
    if (event.key === "ArrowRight") next = (index + 1) % length;
    else if (event.key === "ArrowLeft") next = (index - 1 + length) % length;
    else if (event.key === "Home") next = 0;
    else if (event.key === "End") next = length - 1;

    if (next !== null) {
      event.preventDefault();
      setIndex(next);
      refs.current[next]?.focus();
    }
  }, []);

  const scrollToProcess = useCallback(() => {
    const el = document.getElementById("placement-process");
    if (!el) return;
    el.scrollIntoView({
      behavior: shouldReduceMotion ? "auto" : "smooth",
      block: "start",
    });
  }, [shouldReduceMotion]);

  const revealProps = (delay = 0) =>
    shouldReduceMotion
      ? {}
      : {
          initial: { opacity: 0, y: 20 },
          whileInView: { opacity: 1, y: 0 },
          viewport: { once: true, amount: 0.12 },
          transition: { duration: 0.55, delay, ease: EASE },
        };

  return (
    <div
      className={`min-h-screen transition-colors duration-300 ${
        isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <Seo
        title="Placements"
        description="End-to-end placement support at Kini Edx Hub: career guidance, resume building, mock interviews and hiring partner connections."
        path="/placements"
      />
      <Navbar />

      <main id="main-content">
        {/* Section 01 — Full-Width Cinematic Horizontal Hero */}
        <section
          ref={heroRef}
          aria-roledescription="carousel"
          aria-label="Placement support highlights"
          onMouseEnter={() => setIsInteracting(true)}
          onMouseLeave={() => setIsInteracting(false)}
          onFocus={() => setIsInteracting(true)}
          onBlur={(e) => {
            if (!e.currentTarget.contains(e.relatedTarget)) setIsInteracting(false);
          }}
          onTouchStart={handleTouchStart}
          onTouchEnd={handleTouchEnd}
          className="relative flex min-h-[540px] flex-col justify-between overflow-hidden bg-[#071A2B] text-white sm:min-h-[600px] lg:min-h-[calc(100svh-8rem)]"
        >
          <div aria-hidden="true" className="pointer-events-none absolute inset-0 overflow-hidden">
            <AnimatePresence
              mode="sync"
              initial={false}
              custom={{ direction: slideDirection, reduceMotion: shouldReduceMotion }}
            >
              <motion.div
                key={activeSlide.id}
                custom={{ direction: slideDirection, reduceMotion: shouldReduceMotion }}
                variants={heroSlideVariants}
                initial="enter"
                animate="center"
                exit="exit"
                transition={{ duration: shouldReduceMotion ? 0.01 : 0.95, ease: EASE }}
                className="absolute inset-0 will-change-transform"
              >
                <PhotoWithFallback
                  src={activeSlide.bgImage}
                  alt=""
                  loading="eager"
                  className="h-full w-full object-cover object-[72%_25%] brightness-[1.12] sm:object-[68%_center]"
                />
                <div
                  className="absolute inset-0"
                  style={{
                    background:
                      "linear-gradient(96deg, rgba(7, 26, 43, 0.96) 0%, rgba(7, 26, 43, 0.86) 40%, rgba(7, 26, 43, 0.34) 72%, rgba(7, 26, 43, 0.2) 100%)",
                  }}
                />
                <div
                  className="absolute inset-0"
                  style={{
                    background:
                      "linear-gradient(180deg, rgba(7, 26, 43, 0.3) 0%, rgba(7, 26, 43, 0) 25%, rgba(7, 26, 43, 0.65) 85%, rgba(7, 26, 43, 0.94) 100%)",
                  }}
                />
              </motion.div>
            </AnimatePresence>
          </div>

          <div className="relative z-10 mx-auto flex w-full max-w-[1400px] flex-1 flex-col justify-between px-4 pt-8 pb-6 sm:px-6 sm:pt-12 sm:pb-8 lg:px-8">
            {/* Breadcrumb */}
            <nav
              aria-label="Breadcrumb"
              className="flex flex-wrap items-center gap-2 text-xs text-slate-300"
            >
              <Link to="/" className="transition-colors hover:text-white">
                Home
              </Link>
              <ChevronRight className="h-3.5 w-3.5 text-slate-500" aria-hidden="true" />
              <Link to="/programs" className="transition-colors hover:text-white">
                Programs
              </Link>
              <ChevronRight className="h-3.5 w-3.5 text-slate-500" aria-hidden="true" />
              <span className="font-medium text-[#F39924]" aria-current="page">
                Placements
              </span>
            </nav>

            {/* Left Editorial Content */}
            <div className="my-auto max-w-2xl py-6">
              <p className="font-mono text-xs font-semibold uppercase tracking-[0.2em] text-[#F39924]">
                Placements
              </p>

              <AnimatePresence mode="wait" initial={false}>
                <motion.div key={activeSlide.id}>
                  <h1
                    className="mt-3 font-display text-[2.15rem] font-bold leading-[1.06] tracking-tight text-white sm:text-5xl lg:text-[3.5rem]"
                    style={{ textWrap: "balance" }}
                  >
                    <span className="block overflow-hidden">
                      <motion.span
                        initial={shouldReduceMotion ? false : { y: 36, opacity: 0 }}
                        animate={{ y: 0, opacity: 1 }}
                        exit={shouldReduceMotion ? { opacity: 0 } : { y: -16, opacity: 0 }}
                        transition={{ duration: shouldReduceMotion ? 0.01 : 0.75, ease: EASE }}
                        className="block"
                      >
                        {activeSlide.lead}
                      </motion.span>
                    </span>
                    <span className="mt-1 block overflow-hidden">
                      <motion.span
                        initial={shouldReduceMotion ? false : { y: 36, opacity: 0 }}
                        animate={{ y: 0, opacity: 1 }}
                        exit={shouldReduceMotion ? { opacity: 0 } : { y: -16, opacity: 0 }}
                        transition={{
                          duration: shouldReduceMotion ? 0.01 : 0.8,
                          delay: shouldReduceMotion ? 0 : 0.1,
                          ease: EASE,
                        }}
                        className="block text-[#F39924]"
                      >
                        {activeSlide.accent}
                      </motion.span>
                    </span>
                  </h1>

                  <div className="mt-4 overflow-hidden">
                    <motion.p
                      initial={shouldReduceMotion ? false : { y: 24, opacity: 0 }}
                      animate={{ y: 0, opacity: 1 }}
                      exit={shouldReduceMotion ? { opacity: 0 } : { y: -12, opacity: 0 }}
                      transition={{
                        duration: shouldReduceMotion ? 0.01 : 0.7,
                        delay: shouldReduceMotion ? 0 : 0.18,
                        ease: EASE,
                      }}
                      className="max-w-xl text-sm leading-relaxed text-slate-200 sm:text-base"
                    >
                      {activeSlide.description}
                    </motion.p>
                  </div>
                </motion.div>
              </AnimatePresence>

              {/* Stable Primary & Secondary CTAs */}
              <div className="mt-7 flex flex-wrap items-center gap-3.5">
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] shadow-[0_12px_28px_-10px_rgba(243,153,36,0.5)] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Enquire About Placements</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <button
                  type="button"
                  onClick={scrollToProcess}
                  className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-6 py-3 text-sm font-semibold text-white backdrop-blur-sm transition-colors hover:border-white/45 hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                >
                  <span>Explore Placement Process</span>
                </button>
              </div>
            </div>

            {/* Bottom Carousel Controls */}
            <div className="flex flex-wrap items-center justify-between gap-4 pt-2">
              <div className="flex items-center gap-2" role="group" aria-label="Slide selection">
                {HERO_SLIDES.map((s, idx) => {
                  const isCurrent = idx === activeSlideIdx;
                  return (
                    <button
                      key={s.id}
                      type="button"
                      onClick={() => goToSlide(idx)}
                      aria-label={`Show slide ${idx + 1} of ${HERO_SLIDES.length}`}
                      aria-current={isCurrent ? "true" : undefined}
                      className={`h-2 cursor-pointer rounded-full transition-all duration-300 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        isCurrent ? "w-8 bg-[#F39924]" : "w-2.5 bg-white/35 hover:bg-white/65"
                      }`}
                    />
                  );
                })}
              </div>

              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => goToSlide(activeSlideIdx - 1, -1)}
                  aria-label="Previous slide"
                  className="flex h-10 w-10 cursor-pointer items-center justify-center rounded-full border border-white/20 bg-[#071A2B]/70 text-white transition-colors hover:border-[#F39924] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <ChevronLeft className="h-4 w-4" aria-hidden="true" />
                </button>
                <button
                  type="button"
                  onClick={() => goToSlide(activeSlideIdx + 1, 1)}
                  aria-label="Next slide"
                  className="flex h-10 w-10 cursor-pointer items-center justify-center rounded-full border border-white/20 bg-[#071A2B]/70 text-white transition-colors hover:border-[#F39924] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <ChevronRight className="h-4 w-4" aria-hidden="true" />
                </button>
                <button
                  type="button"
                  onClick={() => setIsUserPaused((p) => !p)}
                  aria-pressed={isUserPaused}
                  aria-label={isUserPaused ? "Resume slide rotation" : "Pause slide rotation"}
                  className="inline-flex h-10 cursor-pointer items-center gap-1.5 rounded-full border border-white/20 bg-[#071A2B]/70 px-3.5 text-xs font-medium text-slate-200 transition-colors hover:border-[#F39924] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  {isUserPaused ? (
                    <>
                      <Play className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                      <span>Resume</span>
                    </>
                  ) : (
                    <>
                      <Pause className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                      <span>Pause</span>
                    </>
                  )}
                </button>
              </div>
            </div>
          </div>
        </section>

        {/* Section 02 — Placement Highlights Strip */}
        <section
          aria-label="Placement highlights"
          className="mx-auto max-w-[1400px] px-4 pt-8 pb-6 sm:px-6 lg:px-8"
        >
          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            {PLACEMENT_STATS.map((stat, idx) => {
              const Icon = stat.icon;
              return (
                <motion.div
                  key={stat.label}
                  {...revealProps(idx * 0.06)}
                  className={`flex items-center gap-4 rounded-2xl border p-5 ${
                    isDark
                      ? "border-white/12 bg-[#0F2E49]"
                      : "border-[#E2E8F0] bg-white shadow-sm"
                  }`}
                >
                  <span
                    className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-xl ${
                      isDark
                        ? "bg-[#F39924]/15 text-[#F39924]"
                        : "bg-[#133B5D]/8 text-[#133B5D]"
                    }`}
                  >
                    <Icon className="h-5 w-5" aria-hidden="true" />
                  </span>
                  <div>
                    <p className="font-display text-2xl font-bold leading-none">{stat.value}</p>
                    <p
                      className={`mt-1 text-xs font-medium sm:text-sm ${
                        isDark ? "text-slate-300" : "text-[#475569]"
                      }`}
                    >
                      {stat.label}
                    </p>
                  </div>
                </motion.div>
              );
            })}
          </div>
        </section>

        {/* Section 03 — Placement Support Overview */}
        <section
          aria-labelledby="placement-support-heading"
          className="mx-auto max-w-[1400px] px-4 py-10 sm:px-6 sm:py-14 lg:px-8"
        >
          <div className="grid items-center gap-8 lg:grid-cols-12">
            <motion.div {...revealProps(0)} className="lg:col-span-4">
              <p
                className={`font-mono text-xs font-semibold uppercase tracking-[0.18em] ${
                  isDark ? "text-[#F39924]" : "text-[#B6630F]"
                }`}
              >
                Placement Support
              </p>
              <h2
                id="placement-support-heading"
                className="mt-2 font-display text-2xl font-bold tracking-tight sm:text-3xl"
              >
                Your career growth is our{" "}
                <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>priority.</span>
              </h2>
              <p
                className={`mt-3 text-sm leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                End-to-end placement support that helps you get career-ready, crack interviews,
                and land the right opportunities.
              </p>
            </motion.div>

            <motion.ul {...revealProps(0.08)} className="space-y-3 lg:col-span-4">
              {SUPPORT_HIGHLIGHTS.map((item) => (
                <li
                  key={item}
                  className={`flex items-center gap-3 rounded-xl border px-4 py-3 text-xs font-semibold sm:text-sm ${
                    isDark
                      ? "border-white/10 bg-[#0F2E49] text-slate-100"
                      : "border-[#E2E8F0] bg-white text-[#0F172A]"
                  }`}
                >
                  <CheckCircle2 className="h-4.5 w-4.5 shrink-0 text-[#F39924]" aria-hidden="true" />
                  <span>{item}</span>
                </li>
              ))}
            </motion.ul>

            <motion.div
              {...revealProps(0.14)}
              className="overflow-hidden rounded-2xl border border-[#E2E8F0]/20 shadow-md lg:col-span-4"
            >
              <PhotoWithFallback
                src="https://images.unsplash.com/photo-1600880292203-757bb62b4baf?w=1000&auto=format&fit=crop&q=80"
                alt="Career support discussion in a corporate office"
                className="aspect-[16/10] w-full object-cover"
              />
            </motion.div>
          </div>
        </section>

        {/* Section 04 — Interactive Placement Journey (5 Verified Stages) */}
        <section
          id="placement-process"
          aria-labelledby="placement-process-heading"
          className="bg-[#071A2B] py-12 text-white sm:py-16"
        >
          <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="max-w-2xl">
              <p className="font-mono text-xs font-semibold uppercase tracking-[0.18em] text-[#F39924]">
                Placement Journey
              </p>
              <h2
                id="placement-process-heading"
                className="mt-2 font-display text-2xl font-bold tracking-tight sm:text-3xl"
              >
                Our placement{" "}
                <span className="text-[#F39924]">process.</span>
              </h2>
            </div>

            <div
              role="tablist"
              aria-label="Placement process stages"
              className="mt-7 grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-5"
            >
              {PROCESS_STEPS.map((step, idx) => {
                const Icon = step.icon;
                const isSelected = idx === selectedStepIdx;
                return (
                  <button
                    key={step.id}
                    ref={(el) => {
                      stepRefs.current[idx] = el;
                    }}
                    id={`process-tab-${step.id}`}
                    type="button"
                    role="tab"
                    aria-selected={isSelected}
                    aria-controls="process-detail-panel"
                    tabIndex={isSelected ? 0 : -1}
                    onClick={() => setSelectedStepIdx(idx)}
                    onKeyDown={(e) =>
                      handleTabKeyDown(
                        e,
                        idx,
                        PROCESS_STEPS.length,
                        setSelectedStepIdx,
                        stepRefs
                      )
                    }
                    className={`flex min-h-[124px] cursor-pointer flex-col justify-between rounded-2xl border p-4 text-left transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                      isSelected
                        ? "border-[#F39924] bg-[#0F2E49] shadow-[0_12px_30px_-14px_rgba(243,153,36,0.45)]"
                        : "border-white/12 bg-[#0B2237] hover:border-white/30"
                    }`}
                  >
                    <span className="flex h-9 w-9 items-center justify-center rounded-xl border border-[#F39924]/30 bg-[#F39924]/15 text-[#F39924]">
                      <Icon className="h-4.5 w-4.5" aria-hidden="true" />
                    </span>
                    <div className="mt-3">
                      <h3 className="font-display text-sm font-bold text-white">{step.title}</h3>
                      <p className="mt-1 line-clamp-2 text-xs text-slate-300">{step.detail}</p>
                    </div>
                  </button>
                );
              })}
            </div>

            {/* Progress Bar Below Cards (clear of icons/text) */}
            <div aria-hidden="true" className="mt-4 h-1 w-full overflow-hidden rounded-full bg-white/10">
              <motion.div
                animate={{
                  width: `${((selectedStepIdx + 1) / PROCESS_STEPS.length) * 100}%`,
                }}
                transition={{ duration: shouldReduceMotion ? 0.01 : 0.3, ease: EASE }}
                className="h-full rounded-full bg-[#F39924]"
              />
            </div>

            <div
              id="process-detail-panel"
              role="tabpanel"
              aria-labelledby={`process-tab-${activeStep.id}`}
              className="mt-4 rounded-xl border border-white/12 bg-[#0F2E49]/75 px-5 py-4 text-xs text-slate-200 sm:text-sm"
            >
              <span className="font-semibold text-[#F39924]">{activeStep.title}:</span>{" "}
              {activeStep.detail}
            </div>
          </div>
        </section>

        {/* Section 05 — Career Preparation (Interactive Editorial Split) */}
        <section
          aria-labelledby="career-prep-heading"
          className="mx-auto max-w-[1400px] px-4 py-12 sm:px-6 sm:py-16 lg:px-8"
        >
          <div className="grid items-center gap-8 lg:grid-cols-12 lg:gap-10">
            <motion.div
              {...revealProps(0)}
              className="overflow-hidden rounded-2xl border border-[#E2E8F0]/20 shadow-md lg:col-span-5"
            >
              <PhotoWithFallback
                src="https://images.unsplash.com/photo-1531482615713-2afd69097998?w=1000&auto=format&fit=crop&q=80"
                alt="Graduate career preparation and mock interview mentoring"
                className="aspect-[16/11] w-full object-cover"
              />
            </motion.div>

            <div className="lg:col-span-7">
              <h2
                id="career-prep-heading"
                className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
              >
                What Placement Support{" "}
                <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>Covers</span>
              </h2>
              <p
                className={`mt-2 text-sm leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                Select a service to explore how our career support team prepares learners for
                technical and stakeholder interviews.
              </p>

              <div
                role="tablist"
                aria-label="Placement preparation services"
                className="mt-5 grid grid-cols-2 gap-2.5 sm:grid-cols-3"
              >
                {PREPARATION_SERVICES.map((svc, idx) => {
                  const Icon = svc.icon;
                  const isSelected = idx === selectedServiceIdx;
                  return (
                    <button
                      key={svc.id}
                      ref={(el) => {
                        serviceRefs.current[idx] = el;
                      }}
                      id={`service-tab-${svc.id}`}
                      type="button"
                      role="tab"
                      aria-selected={isSelected}
                      aria-controls="service-detail-panel"
                      tabIndex={isSelected ? 0 : -1}
                      onClick={() => setSelectedServiceIdx(idx)}
                      onKeyDown={(e) =>
                        handleTabKeyDown(
                          e,
                          idx,
                          PREPARATION_SERVICES.length,
                          setSelectedServiceIdx,
                          serviceRefs
                        )
                      }
                      className={`flex min-h-[76px] cursor-pointer flex-col items-start justify-between rounded-xl border p-3.5 text-left transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        isSelected
                          ? "border-[#F39924] bg-[#071A2B] text-white"
                          : isDark
                            ? "border-white/12 bg-[#0F2E49] text-slate-200 hover:border-white/30"
                            : "border-[#E2E8F0] bg-white text-[#0F172A] hover:border-[#133B5D]/40"
                      }`}
                    >
                      <Icon
                        className={`h-4 w-4 ${
                          isSelected
                            ? "text-[#F39924]"
                            : isDark
                              ? "text-[#F39924]"
                              : "text-[#133B5D]"
                        }`}
                        aria-hidden="true"
                      />
                      <span className="mt-2 font-display text-xs font-semibold leading-snug">
                        {svc.title}
                      </span>
                    </button>
                  );
                })}
              </div>

              <div
                id="service-detail-panel"
                role="tabpanel"
                aria-labelledby={`service-tab-${activeService.id}`}
                className={`mt-4 rounded-xl border p-4 text-xs sm:text-sm ${
                  isDark
                    ? "border-white/12 bg-[#0F2E49] text-slate-200"
                    : "border-[#E2E8F0] bg-white text-[#0F172A] shadow-sm"
                }`}
              >
                <p className="font-display font-semibold">{activeService.title}</p>
                <p className={`mt-1 ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                  {activeService.detail}
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Section 06 — Job Opportunities & Career Support Beyond Training */}
        <section
          aria-label="Job opportunities and ongoing career support"
          className="mx-auto max-w-[1400px] px-4 pb-12 sm:px-6 lg:px-8"
        >
          <div className="grid gap-6 md:grid-cols-2">
            <motion.div
              {...revealProps(0)}
              className={`rounded-2xl border p-6 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 className="font-display text-lg font-bold">Job Opportunities</h2>
              <p
                className={`mt-2 text-xs leading-relaxed sm:text-sm ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                Opportunities through our corporate partners, internship hosts, and direct hiring
                initiatives for eligible students.
              </p>
              <ul className="mt-4 space-y-2.5">
                {JOB_OPPORTUNITY_POINTS.map((point) => (
                  <li
                    key={point}
                    className={`flex items-center gap-2.5 text-xs font-medium sm:text-sm ${
                      isDark ? "text-slate-200" : "text-[#0F172A]"
                    }`}
                  >
                    <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            <motion.div
              {...revealProps(0.08)}
              className={`rounded-2xl border p-6 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 className="font-display text-lg font-bold">Career Support Beyond Training</h2>
              <p
                className={`mt-2 text-xs leading-relaxed sm:text-sm ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                We support you beyond the classroom to help you become industry-ready and
                confident.
              </p>
              <ul className="mt-4 space-y-2.5">
                {CAREER_SUPPORT_POINTS.map((point) => (
                  <li
                    key={point}
                    className={`flex items-center gap-2.5 text-xs font-medium sm:text-sm ${
                      isDark ? "text-slate-200" : "text-[#0F172A]"
                    }`}
                  >
                    <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </motion.div>
          </div>
        </section>

        {/* Section 07 — Cinematic Final CTA */}
        <section
          aria-labelledby="placements-cta-heading"
          className="mx-auto max-w-[1400px] px-4 pb-16 sm:px-6 lg:px-8"
        >
          <div className="relative overflow-hidden rounded-2xl bg-[#071A2B] px-6 py-10 text-white shadow-xl sm:px-10 sm:py-12">
            <div
              aria-hidden="true"
              className="pointer-events-none absolute inset-0"
              style={{
                background:
                  "radial-gradient(50% 60% at 85% 40%, rgba(243, 153, 36, 0.16) 0%, transparent 72%), linear-gradient(95deg, #071A2B 0%, #0F2E49 100%)",
              }}
            />

            <div className="relative z-10 flex flex-col items-start justify-between gap-6 lg:flex-row lg:items-center">
              <div className="max-w-xl">
                <h2
                  id="placements-cta-heading"
                  className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
                >
                  Take Your Next{" "}
                  <span className="text-[#F39924]">Career Step.</span>
                </h2>
                <p className="mt-2 text-sm leading-relaxed text-slate-200">
                  Connect with our placement team and take the next step towards your career goals.
                </p>
              </div>

              <div className="flex flex-wrap items-center gap-3">
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className="inline-flex min-h-[46px] cursor-pointer items-center gap-2 rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Enquire About Placements</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <Link
                  to="/contact"
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-5 py-3 text-sm font-semibold text-white transition-colors hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Contact Studio</span>
                </Link>
              </div>
            </div>
          </div>
        </section>
      </main>

      <Suspense fallback={null}>
        <Footer compact />
      </Suspense>

      {isEnquiryOpen && (
        <Suspense fallback={null}>
          <EnquiryWidget
            isOpen={isEnquiryOpen}
            onClose={() => setIsEnquiryOpen(false)}
            variant="placement"
          />
        </Suspense>
      )}
    </div>
  );
}
