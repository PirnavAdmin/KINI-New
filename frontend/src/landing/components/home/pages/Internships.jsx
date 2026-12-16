import { Suspense, lazy, useCallback, useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  ArrowRight,
  Award,
  Briefcase,
  CalendarClock,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Code2,
  Database,
  FileSearch,
  Mail,
  MessageCircle,
  MessageSquare,
  Pause,
  Percent,
  Play,
  Rocket,
  ShieldCheck,
  Star,
  Users,
  Wrench,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const Footer = lazy(() => import("@landing-shared/components/Footer"));
const EnquiryWidget = lazy(() => import("./EnquiryWidget"));

const EASE = [0.22, 1, 0.36, 1];
const SLIDE_INTERVAL_MS = 6500;

const HERO_SLIDES = [
  {
    id: "projects",
    lines: ["Real projects,", "a real mentor,"],
    accent: "a real outcome.",
    paragraph:
      "Built around live project work — not shadowing. Interns ship something they can point to, with a mentor checking in all the way.",
    bgImage: "/assets/internships/intern-hero-1.jpg",
  },
  {
    id: "mentorship",
    lines: ["Real companies,", "real stakeholders,"],
    accent: "real experience.",
    paragraph:
      "Projects are scoped directly with partner companies — feature work, data projects, and internal tooling. Not busywork.",
    bgImage: "/assets/internships/intern-hero-2.jpg",
  },
  {
    id: "practical",
    lines: ["A mentor who's", "actually there,"],
    accent: "the whole way.",
    paragraph:
      "Every intern is paired with a dedicated mentor for the full duration — scheduled check-ins, and open access for ad-hoc questions.",
    bgImage: "/assets/internships/intern-hero-3.jpg",
  },
  {
    id: "career",
    lines: ["Finish with proof,", "not just"],
    accent: "a certificate.",
    paragraph:
      "A verifiable certificate documenting your track, duration, and project scope — ready to share on LinkedIn and your résumé.",
    bgImage: "/assets/internships/intern-hero-4.jpg",
  },
];

const INTERNSHIP_HIGHLIGHTS = [
  {
    icon: CalendarClock,
    title: "Duration",
    detail: "8–24 weeks, agreed before onboarding.",
  },
  {
    icon: Briefcase,
    title: "Stipend",
    detail: "Confirmed at offer stage, varies by track.",
  },
  {
    icon: Percent,
    title: "Conversion Rate",
    detail: "Eligible completers are offered further opportunities.",
  },
];

const OVERVIEW_BENEFITS = [
  "Real industry-style projects",
  "Guidance from expert mentors",
  "Practical learning and evaluation",
  "Opportunity for future roles",
];

const ELIGIBILITY_ITEMS = [
  "Enrolled in or a recent graduate of a relevant technical program",
  "Foundations module completed for the chosen track",
  "Available for the full duration without overlapping commitments",
];

const SELECTION_STEPS = [
  {
    id: "application",
    icon: FileSearch,
    title: "Application",
    detail: "Background and track preference reviewed.",
  },
  {
    id: "screening",
    icon: Code2,
    title: "Screening",
    detail: "Short technical assessment for the domain.",
  },
  {
    id: "interview",
    icon: MessageCircle,
    title: "Interview",
    detail: "Conversation with a mentor to confirm fit.",
  },
  {
    id: "onboarding",
    icon: Mail,
    title: "Onboarding",
    detail: "Start date, mentor, and project brief issued.",
  },
];

const PROJECT_TYPES = [
  {
    id: "feature",
    icon: Code2,
    title: "Live Product Features",
    detail: "Feature work on live internal or partner-facing products.",
  },
  {
    id: "data",
    icon: Database,
    title: "Applied Data Projects",
    detail: "Applied data projects on real, anonymised datasets.",
  },
  {
    id: "tooling",
    icon: Wrench,
    title: "Internal Tooling & Automation",
    detail: "Internal tooling and automation builds.",
  },
];

const EVALUATION_POINTS = [
  "Milestone-based evaluations",
  "Regular feedback and check-ins",
  "Final review and outcome discussion",
];

const CERTIFICATE_POINTS = [
  "Verifiable certificate of completion",
  "Includes project scope and duration",
  "Share on LinkedIn and résumés",
];

const WHY_INTERN_POINTS = [
  "Work scoped around real projects, not shadowing",
  "Dedicated mentor paired for the full duration",
  "Milestone evaluations with structured feedback",
  "Eligible completers considered for further opportunities",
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

export default function Internships() {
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
  const [selectedProjectIdx, setSelectedProjectIdx] = useState(0);

  const heroRef = useRef(null);
  const touchStartRef = useRef(null);
  const stepRefs = useRef([]);
  const projectRefs = useRef([]);

  const activeSlide = HERO_SLIDES[activeSlideIdx] || HERO_SLIDES[0];
  const activeStep = SELECTION_STEPS[selectedStepIdx];
  const activeProject = PROJECT_TYPES[selectedProjectIdx];

  // Preload next hero slide image to prevent blank frames
  useEffect(() => {
    const nextIdx = (activeSlideIdx + 1) % HERO_SLIDES.length;
    const nextSrc = HERO_SLIDES[nextIdx]?.bgImage;
    if (nextSrc) {
      const img = new Image();
      img.src = nextSrc;
    }
  }, [activeSlideIdx]);

  // Pause hero auto-rotation when scrolled out of view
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

  // Pause hero auto-rotation when tab is hidden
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

  const scrollToSelection = useCallback(() => {
    const el = document.getElementById("selection-process");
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
        title="Internships"
        description="Gain real-world experience with Kini Edx Hub's internship program — live project work, dedicated mentorship, and verifiable certification."
        path="/internships"
      />
      <Navbar />

      <main id="main-content">
        {/* Section 01 — Full-Width Cinematic Horizontal Hero */}
        <section
          ref={heroRef}
          aria-roledescription="carousel"
          aria-label="Internship highlights showcase"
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
          {/* Full-Bleed Sliding Photography Layer */}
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
                transition={{
                  duration: shouldReduceMotion ? 0.01 : 0.95,
                  ease: EASE,
                }}
                className="absolute inset-0 will-change-transform"
              >
                <img
                  src={activeSlide.bgImage}
                  alt=""
                  width={1920}
                  height={1080}
                  loading="eager"
                  fetchPriority={activeSlideIdx === 0 ? "high" : "auto"}
                  className="h-full w-full object-cover object-[72%_25%] brightness-[1.15] sm:object-[68%_center]"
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
                Internships
              </span>
            </nav>

            {/* Left Editorial Content */}
            <div className="my-auto max-w-2xl py-6">
              <p className="font-mono text-xs font-semibold uppercase tracking-[0.2em] text-[#F39924]">
                Internships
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
                        {activeSlide.lines.join(" ")}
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
                      {activeSlide.paragraph}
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
                  <span>Enquire About Internship</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <button
                  type="button"
                  onClick={scrollToSelection}
                  className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-6 py-3 text-sm font-semibold text-white backdrop-blur-sm transition-colors hover:border-white/45 hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                >
                  <span>How It Works</span>
                </button>
              </div>
            </div>

            {/* Bottom Carousel Controls (Progress Dots, Prev/Next, Pause/Resume) */}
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

        {/* Section 02 — Internship Highlights */}
        <section
          aria-label="Internship highlights"
          className="mx-auto max-w-[1400px] px-4 pt-8 pb-6 sm:px-6 lg:px-8"
        >
          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            {INTERNSHIP_HIGHLIGHTS.map((stat, idx) => {
              const Icon = stat.icon;
              return (
                <motion.div
                  key={stat.title}
                  {...revealProps(idx * 0.06)}
                  className={`flex items-start gap-3.5 rounded-2xl border p-5 ${
                    isDark
                      ? "border-white/12 bg-[#0F2E49]"
                      : "border-[#E2E8F0] bg-white shadow-sm"
                  }`}
                >
                  <span
                    className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${
                      isDark
                        ? "bg-[#F39924]/15 text-[#F39924]"
                        : "bg-[#133B5D]/8 text-[#133B5D]"
                    }`}
                  >
                    <Icon className="h-5 w-5" aria-hidden="true" />
                  </span>
                  <div>
                    <h2 className="font-display text-sm font-bold">{stat.title}</h2>
                    <p
                      className={`mt-1 text-xs leading-relaxed sm:text-sm ${
                        isDark ? "text-slate-300" : "text-[#475569]"
                      }`}
                    >
                      {stat.detail}
                    </p>
                  </div>
                </motion.div>
              );
            })}
          </div>
        </section>

        {/* Section 03 — Internship Program Overview */}
        <section
          aria-labelledby="overview-heading"
          className="mx-auto max-w-[1400px] px-4 py-10 sm:px-6 sm:py-14 lg:px-8"
        >
          <div className="grid items-center gap-8 lg:grid-cols-12">
            <motion.div {...revealProps(0)} className="lg:col-span-4">
              <p
                className={`font-mono text-xs font-semibold uppercase tracking-[0.18em] ${
                  isDark ? "text-[#F39924]" : "text-[#B6630F]"
                }`}
              >
                Program Overview
              </p>
              <h2
                id="overview-heading"
                className="mt-2 font-display text-2xl font-bold tracking-tight sm:text-3xl"
              >
                A real project,{" "}
                <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>
                  from day one.
                </span>
              </h2>
              <p
                className={`mt-3 text-sm leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                Every intern is paired with a mentor and scoped work that goes onto a resume
                &mdash; not busywork, not shadowing.
              </p>
            </motion.div>

            <motion.ul {...revealProps(0.08)} className="space-y-3 lg:col-span-4">
              {OVERVIEW_BENEFITS.map((benefit) => (
                <li
                  key={benefit}
                  className={`flex items-center gap-3 rounded-xl border px-4 py-3 text-xs font-semibold sm:text-sm ${
                    isDark
                      ? "border-white/10 bg-[#0F2E49] text-slate-100"
                      : "border-[#E2E8F0] bg-white text-[#0F172A]"
                  }`}
                >
                  <CheckCircle2 className="h-4.5 w-4.5 shrink-0 text-[#F39924]" aria-hidden="true" />
                  <span>{benefit}</span>
                </li>
              ))}
            </motion.ul>

            <motion.div
              {...revealProps(0.14)}
              className="overflow-hidden rounded-2xl border border-[#E2E8F0]/20 shadow-md lg:col-span-4"
            >
              <img
                src="/assets/internships/intern-overview.jpg"
                alt="Intern working on a live software project in a modern workspace"
                width={800}
                height={450}
                loading="lazy"
                className="aspect-[16/10] w-full object-cover"
              />
            </motion.div>
          </div>
        </section>

        {/* Section 04 — Eligibility & Interactive Selection Process */}
        <section
          id="selection-process"
          aria-labelledby="selection-heading"
          className="mx-auto max-w-[1400px] px-4 py-10 sm:px-6 sm:py-12 lg:px-8"
        >
          <div className="grid gap-6 lg:grid-cols-12">
            {/* Eligibility */}
            <motion.div
              {...revealProps(0)}
              className={`rounded-2xl border p-6 lg:col-span-5 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 className="font-display text-lg font-bold">Eligibility</h2>
              <ul className="mt-4 space-y-3">
                {ELIGIBILITY_ITEMS.map((item) => (
                  <li
                    key={item}
                    className={`flex items-start gap-2.5 text-xs leading-relaxed sm:text-sm ${
                      isDark ? "text-slate-300" : "text-[#475569]"
                    }`}
                  >
                    <CheckCircle2
                      className="mt-0.5 h-4 w-4 shrink-0 text-[#F39924]"
                      aria-hidden="true"
                    />
                    <span>{item}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            {/* Interactive Selection Process */}
            <div
              className={`rounded-2xl border p-6 lg:col-span-7 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 id="selection-heading" className="font-display text-lg font-bold">
                Selection Process
              </h2>

              <div
                role="tablist"
                aria-label="Internship selection stages"
                className="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-4"
              >
                {SELECTION_STEPS.map((step, idx) => {
                  const Icon = step.icon;
                  const isSelected = idx === selectedStepIdx;
                  return (
                    <button
                      key={step.id}
                      ref={(el) => {
                        stepRefs.current[idx] = el;
                      }}
                      id={`selection-tab-${step.id}`}
                      type="button"
                      role="tab"
                      aria-selected={isSelected}
                      aria-controls="selection-detail-panel"
                      tabIndex={isSelected ? 0 : -1}
                      onClick={() => setSelectedStepIdx(idx)}
                      onKeyDown={(e) =>
                        handleTabKeyDown(
                          e,
                          idx,
                          SELECTION_STEPS.length,
                          setSelectedStepIdx,
                          stepRefs
                        )
                      }
                      className={`flex min-h-[82px] cursor-pointer flex-col justify-between rounded-xl border p-3.5 text-left transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        isSelected
                          ? "border-[#F39924] bg-[#071A2B] text-white"
                          : isDark
                            ? "border-white/10 bg-[#071A2B]/60 text-slate-300 hover:border-white/30"
                            : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A] hover:border-[#133B5D]/40"
                      }`}
                    >
                      <Icon
                        className={`h-4.5 w-4.5 ${
                          isSelected ? "text-[#F39924]" : isDark ? "text-slate-300" : "text-[#133B5D]"
                        }`}
                        aria-hidden="true"
                      />
                      <span className="mt-2 font-display text-xs font-semibold sm:text-sm">
                        {step.title}
                      </span>
                    </button>
                  );
                })}
              </div>

              {/* Animated Connector Progress Track (clear of text/icons) */}
              <div
                aria-hidden="true"
                className={`mt-3 h-1 w-full overflow-hidden rounded-full ${
                  isDark ? "bg-white/10" : "bg-[#E2E8F0]"
                }`}
              >
                <motion.div
                  animate={{
                    width: `${((selectedStepIdx + 1) / SELECTION_STEPS.length) * 100}%`,
                  }}
                  transition={{ duration: shouldReduceMotion ? 0.01 : 0.3, ease: EASE }}
                  className="h-full rounded-full bg-[#F39924]"
                />
              </div>

              <div
                id="selection-detail-panel"
                role="tabpanel"
                aria-labelledby={`selection-tab-${activeStep.id}`}
                className={`mt-4 rounded-xl border p-4 text-xs sm:text-sm ${
                  isDark
                    ? "border-white/10 bg-[#071A2B]/60 text-slate-200"
                    : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
                }`}
              >
                <span className="font-semibold text-[#F39924]">{activeStep.title}:</span>{" "}
                {activeStep.detail}
              </div>
            </div>
          </div>
        </section>

        {/* Section 05 — Interactive Nature of Projects (Deep Navy Explorer) */}
        <section
          aria-labelledby="projects-heading"
          className="bg-[#071A2B] py-12 text-white sm:py-16"
        >
          <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col justify-between gap-4 lg:flex-row lg:items-end">
              <div>
                <h2 id="projects-heading" className="font-display text-2xl font-bold sm:text-3xl">
                  Nature of <span className="text-[#F39924]">Projects</span>
                </h2>
                <p className="mt-1.5 max-w-2xl text-sm text-slate-300">
                  Select projects are scoped directly with partner companies, giving interns
                  exposure to real stakeholder requirements and review cycles.
                </p>
              </div>
            </div>

            <div
              role="tablist"
              aria-label="Internship project categories"
              className="mt-7 grid gap-4 md:grid-cols-3"
            >
              {PROJECT_TYPES.map((proj, idx) => {
                const Icon = proj.icon;
                const isSelected = idx === selectedProjectIdx;
                return (
                  <button
                    key={proj.id}
                    ref={(el) => {
                      projectRefs.current[idx] = el;
                    }}
                    id={`project-tab-${proj.id}`}
                    type="button"
                    role="tab"
                    aria-selected={isSelected}
                    aria-controls="project-detail-panel"
                    tabIndex={isSelected ? 0 : -1}
                    onClick={() => setSelectedProjectIdx(idx)}
                    onKeyDown={(e) =>
                      handleTabKeyDown(
                        e,
                        idx,
                        PROJECT_TYPES.length,
                        setSelectedProjectIdx,
                        projectRefs
                      )
                    }
                    className={`flex cursor-pointer flex-col items-start rounded-2xl border p-5 text-left transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                      isSelected
                        ? "border-[#F39924] bg-[#0F2E49] shadow-[0_12px_30px_-14px_rgba(243,153,36,0.45)]"
                        : "border-white/12 bg-[#0B2237] hover:border-white/30"
                    }`}
                  >
                    <span className="flex h-10 w-10 items-center justify-center rounded-xl border border-[#F39924]/30 bg-[#F39924]/15 text-[#F39924]">
                      <Icon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <h3 className="mt-4 font-display text-base font-bold text-white">
                      {proj.title}
                    </h3>
                    <p className="mt-1.5 text-xs leading-relaxed text-slate-300 sm:text-sm">
                      {proj.detail}
                    </p>
                  </button>
                );
              })}
            </div>

            <div
              id="project-detail-panel"
              role="tabpanel"
              aria-labelledby={`project-tab-${activeProject.id}`}
              className="mt-4 rounded-xl border border-white/12 bg-[#0F2E49]/75 px-5 py-3.5 text-xs text-slate-200 sm:text-sm"
            >
              <span className="font-semibold text-[#F39924]">Industry Involvement:</span>{" "}
              {activeProject.detail}
            </div>
          </div>
        </section>

        {/* Section 06 — Mentor Support and Evaluation */}
        <section
          aria-label="Mentor support and evaluation"
          className="mx-auto max-w-[1400px] px-4 py-12 sm:px-6 sm:py-16 lg:px-8"
        >
          <div className="grid items-center gap-6 lg:grid-cols-12">
            <motion.div
              {...revealProps(0)}
              className="overflow-hidden rounded-2xl border border-[#E2E8F0]/20 shadow-md lg:col-span-4"
            >
              <img
                src="/assets/internships/intern-mentor.jpg"
                alt="Mentor guiding interns during a project review"
                width={800}
                height={450}
                loading="lazy"
                className="aspect-[16/10] w-full object-cover"
              />
            </motion.div>

            <motion.div
              {...revealProps(0.08)}
              className={`rounded-2xl border p-6 lg:col-span-4 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <div className="flex items-center gap-2.5">
                <Users className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
                <h2 className="font-display text-lg font-bold">Mentor Support</h2>
              </div>
              <p
                className={`mt-3 text-xs leading-relaxed sm:text-sm ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                Each intern is paired with a dedicated mentor for the full duration, with
                scheduled check-ins and open access for ad-hoc questions.
              </p>
            </motion.div>

            <motion.div
              {...revealProps(0.14)}
              className={`rounded-2xl border p-6 lg:col-span-4 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <div className="flex items-center gap-2.5">
                <ShieldCheck className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
                <h2 className="font-display text-lg font-bold">Evaluation Process</h2>
              </div>
              <p
                className={`mt-2 text-xs leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                Mentors evaluate against milestones set at onboarding, with a final review at
                project close.
              </p>
              <ul className="mt-3 space-y-2">
                {EVALUATION_POINTS.map((point) => (
                  <li
                    key={point}
                    className={`flex items-center gap-2 text-xs font-medium sm:text-sm ${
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

        {/* Section 07 & 08 — Internship Certification & Why Intern with KINI? */}
        <section
          aria-label="Internship certification and benefits"
          className="mx-auto max-w-[1400px] px-4 pb-12 sm:px-6 lg:px-8"
        >
          <div className="grid gap-6 lg:grid-cols-12">
            {/* Certification */}
            <motion.div
              {...revealProps(0)}
              className={`grid items-center gap-6 rounded-2xl border p-6 sm:grid-cols-2 lg:col-span-7 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <div>
                <div className="flex items-center gap-2.5">
                  <Award className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
                  <h2 className="font-display text-lg font-bold">Internship Certification</h2>
                </div>
                <p
                  className={`mt-2 text-xs leading-relaxed sm:text-sm ${
                    isDark ? "text-slate-300" : "text-[#475569]"
                  }`}
                >
                  Completers receive a certificate documenting the track, duration, and project
                  scope.
                </p>
                <ul className="mt-4 space-y-2">
                  {CERTIFICATE_POINTS.map((point) => (
                    <li
                      key={point}
                      className={`flex items-center gap-2 text-xs font-medium sm:text-sm ${
                        isDark ? "text-slate-200" : "text-[#0F172A]"
                      }`}
                    >
                      <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                      <span>{point}</span>
                    </li>
                  ))}
                </ul>
              </div>

              {/* Clearly Labeled Illustrative Certificate Layout */}
              <div
                className={`rounded-xl border p-5 text-center ${
                  isDark
                    ? "border-white/15 bg-[#071A2B]"
                    : "border-[#E2E8F0] bg-[#FAF9F6]"
                }`}
              >
                <p
                  className={`font-mono text-[10px] font-semibold uppercase tracking-[0.18em] ${
                    isDark ? "text-[#F39924]" : "text-[#B6630F]"
                  }`}
                >
                  Illustrative Preview &middot; Sample Layout
                </p>
                <p className="mt-3 font-display text-base font-bold">
                  Certificate of Internship Completion
                </p>
                <p
                  className={`mt-2 text-xs leading-relaxed ${
                    isDark ? "text-slate-300" : "text-[#475569]"
                  }`}
                >
                  Documents learner track, verified duration, and completed project scope at
                  Kini Edx Hub.
                </p>
                <div
                  className={`mt-4 inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-[11px] font-medium ${
                    isDark
                      ? "border-[#F39924]/30 text-[#F39924]"
                      : "border-[#133B5D]/20 text-[#133B5D]"
                  }`}
                >
                  <Rocket className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>Track &amp; Project Scope</span>
                </div>
              </div>
            </motion.div>

            {/* Why Intern with KINI? */}
            <motion.div
              {...revealProps(0.08)}
              className="rounded-2xl bg-[#071A2B] p-6 text-white shadow-sm lg:col-span-5"
            >
              <div className="flex items-center gap-2.5">
                <Star className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
                <h2 className="font-display text-lg font-bold">Why Intern with KINI?</h2>
              </div>
              <ul className="mt-4 space-y-3">
                {WHY_INTERN_POINTS.map((point) => (
                  <li key={point} className="flex items-start gap-2.5 text-xs leading-relaxed text-slate-200 sm:text-sm">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </motion.div>
          </div>
        </section>

        {/* Section 09 — Cinematic Final CTA */}
        <section
          aria-labelledby="internships-cta-heading"
          className="mx-auto max-w-[1400px] px-4 pb-16 sm:px-6 lg:px-8"
        >
          <div className="relative overflow-hidden rounded-2xl bg-[#071A2B] px-6 py-10 text-white shadow-xl sm:px-10 sm:py-12">
            <div aria-hidden="true" className="pointer-events-none absolute inset-0">
              <img
                src="/assets/internships/intern-cta.jpg"
                alt=""
                width={1400}
                height={500}
                loading="lazy"
                className="h-full w-full object-cover opacity-35"
              />
              <div
                className="absolute inset-0"
                style={{
                  background:
                    "linear-gradient(95deg, rgba(7, 26, 43, 0.96) 0%, rgba(7, 26, 43, 0.84) 55%, rgba(7, 26, 43, 0.65) 100%)",
                }}
              />
            </div>

            <div className="relative z-10 flex flex-col items-start justify-between gap-6 lg:flex-row lg:items-center">
              <div className="max-w-xl">
                <h2
                  id="internships-cta-heading"
                  className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
                >
                  Ready to build your{" "}
                  <span className="text-[#F39924]">future?</span>
                </h2>
                <p className="mt-2 text-sm leading-relaxed text-slate-200">
                  Intern with real projects, real mentors, and real impact.
                </p>
              </div>

              <div className="flex flex-wrap items-center gap-3">
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className="inline-flex min-h-[46px] cursor-pointer items-center gap-2 rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Enquire About Internship</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <Link
                  to="/contact"
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-5 py-3 text-sm font-semibold text-white transition-colors hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Ask About the Next Cohort</span>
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
            variant="internship"
          />
        </Suspense>
      )}
    </div>
  );
}
