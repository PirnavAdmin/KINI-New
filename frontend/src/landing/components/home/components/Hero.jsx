import { useState, useEffect, useRef, useCallback } from "react";
import { Link } from "react-router-dom";
import {
  motion,
  AnimatePresence,
  useReducedMotion,
  useScroll,
  useTransform,
} from "framer-motion";
import {
  ArrowDown,
  ArrowRight,
  BarChart3,
  BrainCircuit,
  CloudCog,
  Code2,
  MessageSquare,
} from "lucide-react";

const EASE = [0.22, 1, 0.36, 1];
const SLIDE_INTERVAL_MS = 4000;

const HERO_SLIDES = [
  {
    id: "web",
    label: "Full Stack Web",
    cardSummary: "Build modern web applications with real-world projects.",
    icon: Code2,
    headlinePrimary: "Empowering Minds.",
    headlineAccent: "Building Futures.",
    summary:
      "Build production web apps from component architecture to database deployment with live mentor code reviews.",
    bgImage: "/assets/hero/hero-fullstack.jpg",
    bgAlt: "Software development learners collaborating over code on a laptop",
    stack: ["React 19", "Node.js", "Laravel"],
  },
  {
    id: "ai",
    label: "AI & Machine Learning",
    cardSummary: "Develop intelligent solutions with AI and data.",
    icon: BrainCircuit,
    headlinePrimary: "Build Intelligent Solutions.",
    headlineAccent: "Shape the Future with AI.",
    summary:
      "Design practical ML pipelines, LLM integrations, and evaluation workflows backed by real enterprise datasets.",
    bgImage: "/assets/hero/hero-ai.jpg",
    bgAlt: "Learners collaborating on machine learning workflows in a computer lab",
    stack: ["Python", "PyTorch", "GenAI"],
  },
  {
    id: "devops",
    label: "DevOps & Cloud",
    cardSummary: "Build, deploy and scale cloud-native applications.",
    icon: CloudCog,
    headlinePrimary: "Build Beyond Boundaries.",
    headlineAccent: "Master the Cloud.",
    summary:
      "Automate CI/CD pipelines, container orchestration, and cloud observability on AWS and Azure.",
    bgImage: "/assets/hero/hero-devops.jpg",
    bgAlt: "Cloud engineering learner configuring infrastructure on a laptop",
    stack: ["Docker", "Kubernetes", "AWS"],
  },
  {
    id: "data",
    label: "Data Analytics",
    cardSummary: "Turn data into insights and career opportunities.",
    icon: BarChart3,
    headlinePrimary: "Turn Data into Insights.",
    headlineAccent: "Build Smarter Futures.",
    summary:
      "Turn raw operational data into executive dashboards, SQL models, and actionable business intelligence.",
    bgImage: "/assets/hero/hero-data.jpg",
    bgAlt: "Data analytics learner reviewing visual metrics on a dark monitor",
    stack: ["SQL", "Power BI", "Python"],
  },
];

const slideVariants = {
  enter: ({ direction, reduceMotion }) =>
    reduceMotion
      ? { opacity: 0 }
      : { x: direction > 0 ? "100%" : "-100%", scale: 1.04, opacity: 0.45 },
  center: { x: "0%", scale: 1, opacity: 1 },
  exit: ({ direction, reduceMotion }) =>
    reduceMotion
      ? { opacity: 0 }
      : { x: direction > 0 ? "-28%" : "28%", scale: 1.02, opacity: 0 },
};

export default function Hero({ onOpenEnquiry }) {
  const [[activeIndex, direction], setSlideState] = useState([0, 1]);
  const [isInViewport, setIsInViewport] = useState(true);
  const [isTabHidden, setIsTabHidden] = useState(
    typeof document !== "undefined" ? document.hidden : false
  );
  const [isInteracting, setIsInteracting] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [cardTilt, setCardTilt] = useState({ rx: 4, ry: -13 });

  const shouldReduceMotion = useReducedMotion();
  const sectionRef = useRef(null);
  const tabRefs = useRef([]);
  const touchStartRef = useRef(null);

  const activeSlide = HERO_SLIDES[activeIndex] || HERO_SLIDES[0];

  const { scrollYProgress } = useScroll({
    target: sectionRef,
    offset: ["start start", "end start"],
  });

  const bgParallaxY = useTransform(
    scrollYProgress,
    [0, 1],
    [0, shouldReduceMotion ? 0 : 48]
  );
  const contentParallaxY = useTransform(
    scrollYProgress,
    [0, 1],
    [0, shouldReduceMotion ? 0 : 18]
  );

  // Preload next slide photography before transition to avoid blank frames
  useEffect(() => {
    const nextIndex = (activeIndex + 1) % HERO_SLIDES.length;
    const nextSrc = HERO_SLIDES[nextIndex]?.bgImage;
    if (nextSrc) {
      const img = new Image();
      img.src = nextSrc;
    }
  }, [activeIndex]);

  // Pause auto-rotation when Hero is outside viewport
  useEffect(() => {
    const node = sectionRef.current;
    if (!node || typeof IntersectionObserver === "undefined") return undefined;

    const observer = new IntersectionObserver(
      ([entry]) => setIsInViewport(entry.isIntersecting),
      { threshold: 0.25 }
    );
    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  // Pause auto-rotation when browser tab is hidden
  useEffect(() => {
    const handleVisibility = () => setIsTabHidden(document.hidden);
    document.addEventListener("visibilitychange", handleVisibility);
    return () => document.removeEventListener("visibilitychange", handleVisibility);
  }, []);

  // Pause auto-rotation if any modal dialog is open
  useEffect(() => {
    if (typeof MutationObserver === "undefined") return undefined;

    const checkModal = () => {
      setIsModalOpen(
        Boolean(document.querySelector('[role="dialog"][aria-modal="true"]'))
      );
    };
    checkModal();

    const observer = new MutationObserver(checkModal);
    observer.observe(document.body, { childList: true, subtree: true });
    return () => observer.disconnect();
  }, []);

  const isAutoPlaying =
    !shouldReduceMotion &&
    isInViewport &&
    !isTabHidden &&
    !isInteracting &&
    !isModalOpen;

  // Single reliable autoplay timer; last-to-first always advances forward (direction = 1)
  useEffect(() => {
    if (!isAutoPlaying) return undefined;
    const timer = window.setInterval(() => {
      setSlideState(([prev]) => [(prev + 1) % HERO_SLIDES.length, 1]);
    }, SLIDE_INTERVAL_MS);
    return () => window.clearInterval(timer);
  }, [isAutoPlaying, activeIndex]);

  const goToSlide = useCallback((targetIndex, explicitDirection) => {
    setSlideState(([prev]) => {
      const total = HERO_SLIDES.length;
      const normalized = ((targetIndex % total) + total) % total;
      if (normalized === prev) return [prev, explicitDirection ?? 1];

      let dir = explicitDirection;
      if (dir === undefined) {
        if (prev === total - 1 && normalized === 0) {
          dir = 1;
        } else if (prev === 0 && normalized === total - 1) {
          dir = -1;
        } else {
          dir = normalized > prev ? 1 : -1;
        }
      }
      return [normalized, dir];
    });
  }, []);

  const handleTabKeyDown = useCallback(
    (event, index) => {
      const total = HERO_SLIDES.length;
      let nextIndex = null;
      let dir = 1;

      if (event.key === "ArrowRight") {
        nextIndex = (index + 1) % total;
        dir = 1;
      } else if (event.key === "ArrowLeft") {
        nextIndex = (index - 1 + total) % total;
        dir = -1;
      } else if (event.key === "Home") {
        nextIndex = 0;
        dir = index === 0 ? 1 : -1;
      } else if (event.key === "End") {
        nextIndex = total - 1;
        dir = index === total - 1 ? 1 : 1;
      }

      if (nextIndex !== null) {
        event.preventDefault();
        goToSlide(nextIndex, dir);
        tabRefs.current[nextIndex]?.focus();
      }
    },
    [goToSlide]
  );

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

      const deltaX = touch.clientX - start.x;
      const deltaY = touch.clientY - start.y;
      if (Math.abs(deltaX) > 48 && Math.abs(deltaX) > Math.abs(deltaY) * 1.2) {
        goToSlide(activeIndex + (deltaX < 0 ? 1 : -1), deltaX < 0 ? 1 : -1);
      }
    },
    [activeIndex, goToSlide]
  );

  const handleScrollExplore = useCallback(() => {
    const nextSection = sectionRef.current?.nextElementSibling;
    if (nextSection) {
      nextSection.scrollIntoView({
        behavior: shouldReduceMotion ? "auto" : "smooth",
        block: "start",
      });
    }
  }, [shouldReduceMotion]);

  const handleHeroMouseMove = useCallback(
    (event) => {
      if (shouldReduceMotion || !sectionRef.current) return;
      const rect = sectionRef.current.getBoundingClientRect();
      const nx = (event.clientX - rect.left) / rect.width - 0.5;
      const ny = (event.clientY - rect.top) / rect.height - 0.5;
      setCardTilt({
        rx: Number((4 - ny * 7).toFixed(2)),
        ry: Number((-13 + nx * 9).toFixed(2)),
      });
    },
    [shouldReduceMotion]
  );

  const handleHeroMouseLeave = useCallback(() => {
    setIsInteracting(false);
    setCardTilt({ rx: 4, ry: -13 });
  }, []);

  const ActiveIcon = activeSlide.icon;

  return (
    <section
      ref={sectionRef}
      aria-roledescription="carousel"
      aria-label="KINI Career Programs Showcase"
      onMouseEnter={() => setIsInteracting(true)}
      onMouseMove={handleHeroMouseMove}
      onMouseLeave={handleHeroMouseLeave}
      onFocus={() => setIsInteracting(true)}
      onBlur={(e) => {
        if (!e.currentTarget.contains(e.relatedTarget)) {
          setIsInteracting(false);
        }
      }}
      onTouchStart={handleTouchStart}
      onTouchEnd={handleTouchEnd}
      className="relative flex min-h-[calc(100svh-4.5rem)] flex-col justify-between overflow-hidden bg-[#071A2B] text-white"
    >
      {/* Full-Bleed Horizontal Sliding Photography Layer */}
      <motion.div
        aria-hidden="true"
        style={{ y: bgParallaxY }}
        className="pointer-events-none absolute inset-0 overflow-hidden"
      >
        <AnimatePresence
          mode="sync"
          initial={false}
          custom={{ direction, reduceMotion: shouldReduceMotion }}
        >
          <motion.div
            key={activeSlide.id}
            custom={{ direction, reduceMotion: shouldReduceMotion }}
            variants={slideVariants}
            initial="enter"
            animate="center"
            exit="exit"
            transition={{
              duration: shouldReduceMotion ? 0.01 : 1.15,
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
              fetchPriority={activeIndex === 0 ? "high" : "auto"}
              className="h-full w-full object-cover object-[72%_25%] brightness-[1.28] contrast-[1.06] saturate-[1.12] sm:object-[68%_center]"
            />

            {/* Subtle warm/cool studio lift on the right subject area */}
            <div
              className="absolute inset-0 mix-blend-screen"
              style={{
                background:
                  "radial-gradient(52% 58% at 74% 40%, rgba(243, 153, 36, 0.14) 0%, rgba(56, 189, 248, 0.10) 45%, transparent 78%)",
              }}
            />

            {/* Layered D3 Navy Contrast Scrim for Left-Side Typography Readability */}
            <div
              className="absolute inset-0"
              style={{
                background:
                  "linear-gradient(96deg, rgba(7, 26, 43, 0.92) 0%, rgba(7, 26, 43, 0.72) 34%, rgba(7, 26, 43, 0.18) 64%, rgba(7, 26, 43, 0.04) 100%)",
              }}
            />
            <div
              className="absolute inset-0"
              style={{
                background:
                  "linear-gradient(180deg, rgba(7, 26, 43, 0.22) 0%, rgba(7, 26, 43, 0) 22%, rgba(7, 26, 43, 0.35) 78%, rgba(7, 26, 43, 0.88) 100%)",
              }}
            />
          </motion.div>
        </AnimatePresence>

        {/* Subtle Ambient Bottom Horizon Wave */}
        <svg
          viewBox="0 0 1440 120"
          preserveAspectRatio="none"
          className="absolute inset-x-0 bottom-0 h-20 w-full opacity-55 sm:h-24"
        >
          <defs>
            <linearGradient id="kini-hero-wave" x1="0%" y1="0%" x2="100%" y2="0%">
              <stop offset="0%" stopColor="#F39924" stopOpacity="0.28" />
              <stop offset="50%" stopColor="#38BDF8" stopOpacity="0.18" />
              <stop offset="100%" stopColor="#F39924" stopOpacity="0.28" />
            </linearGradient>
          </defs>
          <path
            d="M0,78 C240,26 480,108 720,66 C960,24 1200,96 1440,54 L1440,120 L0,120 Z"
            fill="url(#kini-hero-wave)"
          />
          <path
            d="M0,78 C240,26 480,108 720,66 C960,24 1200,96 1440,54"
            fill="none"
            stroke="#F39924"
            strokeOpacity="0.35"
            strokeWidth="1.25"
          />
        </svg>
      </motion.div>

      {/* Main Left-Aligned Editorial Content + Interactive 3D Floating Track Panel */}
      <motion.div
        style={{ y: contentParallaxY }}
        className="relative z-10 mx-auto flex w-full max-w-[84rem] flex-1 flex-col justify-center px-4 pt-10 pb-6 sm:px-6 sm:pt-14 lg:px-8 lg:pt-16"
      >
        {/* Interactive 3D Floating Track Glass Panel (Desktop xl+) */}
        <div
          className="pointer-events-auto absolute top-8 right-6 hidden xl:block"
          style={{ perspective: "1100px" }}
        >
          <button
            type="button"
            onClick={() => goToSlide(activeIndex + 1, 1)}
            aria-label={`Active track ${activeSlide.label}. Click to preview next track.`}
            style={{
              transform: shouldReduceMotion
                ? "none"
                : `rotateX(${cardTilt.rx}deg) rotateY(${cardTilt.ry}deg)`,
              transformStyle: "preserve-3d",
              transition: "transform 220ms cubic-bezier(0.22, 1, 0.36, 1)",
            }}
            className="group relative w-[240px] cursor-pointer overflow-hidden rounded-2xl border border-sky-300/35 bg-[#071A2B]/62 p-4 text-left shadow-[0_24px_56px_-18px_rgba(14,165,233,0.4)] backdrop-blur-md hover:border-[#F39924]/70 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#F39924]"
          >
            <div
              aria-hidden="true"
              className="pointer-events-none absolute inset-0 opacity-60"
              style={{
                background:
                  "linear-gradient(135deg, rgba(56,189,248,0.16) 0%, rgba(7,26,43,0) 55%, rgba(243,153,36,0.14) 100%)",
              }}
            />
            <AnimatePresence mode="wait" initial={false}>
              <motion.div
                key={`3d-${activeSlide.id}`}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, y: -8 }}
                transition={{ duration: shouldReduceMotion ? 0.01 : 0.35, ease: EASE }}
                className="relative z-10"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="flex h-9 w-9 items-center justify-center rounded-xl border border-[#F39924]/45 bg-[#F39924]/20 text-[#F39924] shadow-[0_0_20px_rgba(243,153,36,0.28)]">
                    <ActiveIcon className="h-4.5 w-4.5" aria-hidden="true" />
                  </span>
                  <span className="rounded-full border border-sky-300/25 bg-sky-400/10 px-2 py-0.5 font-['JetBrains_Mono'] text-[10px] font-medium text-sky-200">
                    Live Track
                  </span>
                </div>
                <p className="mt-3 font-['Sora'] text-sm font-semibold leading-snug text-white">
                  {activeSlide.label}
                </p>
                <div className="mt-2.5 flex flex-wrap gap-1.5">
                  {activeSlide.stack.map((tech) => (
                    <span
                      key={tech}
                      className="rounded-md border border-white/15 bg-white/[0.07] px-2 py-0.5 font-['JetBrains_Mono'] text-[10px] text-slate-200"
                    >
                      {tech}
                    </span>
                  ))}
                </div>
              </motion.div>
            </AnimatePresence>
          </button>
        </div>

        <div className="max-w-2xl">
          {/* Eyebrow */}
          <div className="overflow-hidden">
            <motion.p
              initial={shouldReduceMotion ? false : { y: 36, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ duration: shouldReduceMotion ? 0.01 : 0.85, ease: EASE }}
              className="mb-4 text-xs font-semibold tracking-[0.22em] text-[#F39924] uppercase sm:text-[13px]"
            >
              Live Training · Internships · Placements
            </motion.p>
          </div>

          {/* Synchronized Animated Headline & Career Description */}
          <AnimatePresence mode="wait" initial={false}>
            <motion.div
              key={activeSlide.id}
              id="hero-track-panel"
              role="tabpanel"
              aria-labelledby={`hero-tab-${activeSlide.id}`}
            >
              <h1
                className="font-['Sora'] text-[2.25rem] leading-[1.06] font-bold tracking-[-0.03em] text-white sm:text-5xl lg:text-[3.65rem] xl:text-[4.1rem]"
                style={{ textWrap: "balance" }}
              >
                <span className="block overflow-hidden">
                  <motion.span
                    initial={shouldReduceMotion ? false : { y: 44, opacity: 0 }}
                    animate={{ y: 0, opacity: 1 }}
                    exit={shouldReduceMotion ? { opacity: 0 } : { y: -20, opacity: 0 }}
                    transition={{
                      duration: shouldReduceMotion ? 0.01 : 0.95,
                      ease: EASE,
                    }}
                    className="block"
                  >
                    {activeSlide.headlinePrimary}
                  </motion.span>
                </span>

                <span className="mt-1 block overflow-hidden pb-2">
                  <motion.span
                    initial={shouldReduceMotion ? false : { y: 48, opacity: 0 }}
                    animate={{ y: 0, opacity: 1 }}
                    exit={shouldReduceMotion ? { opacity: 0 } : { y: -20, opacity: 0 }}
                    transition={{
                      duration: shouldReduceMotion ? 0.01 : 1.0,
                      delay: shouldReduceMotion ? 0 : 0.12,
                      ease: EASE,
                    }}
                    className="relative inline-block text-[#F39924]"
                  >
                    {activeSlide.headlineAccent}
                    {/* Refined Animated Amber Accent Stroke */}
                    <motion.svg
                      aria-hidden="true"
                      viewBox="0 0 280 12"
                      preserveAspectRatio="none"
                      initial={shouldReduceMotion ? false : { pathLength: 0, opacity: 0 }}
                      animate={{ pathLength: 1, opacity: 1 }}
                      transition={{
                        duration: shouldReduceMotion ? 0.01 : 0.85,
                        delay: shouldReduceMotion ? 0 : 0.35,
                        ease: EASE,
                      }}
                      className="mt-1 block h-2.5 w-full max-w-[320px]"
                    >
                      <motion.path
                        d="M2 9 C78 2, 198 2, 278 7"
                        fill="none"
                        stroke="#F39924"
                        strokeWidth="3"
                        strokeLinecap="round"
                        initial={shouldReduceMotion ? false : { pathLength: 0 }}
                        animate={{ pathLength: 1 }}
                        transition={{
                          duration: shouldReduceMotion ? 0.01 : 0.85,
                          delay: shouldReduceMotion ? 0 : 0.35,
                          ease: EASE,
                        }}
                      />
                    </motion.svg>
                  </motion.span>
                </span>
              </h1>

              <div className="mt-3 overflow-hidden sm:mt-4">
                <motion.p
                  initial={shouldReduceMotion ? false : { y: 36, opacity: 0 }}
                  animate={{ y: 0, opacity: 1 }}
                  exit={shouldReduceMotion ? { opacity: 0 } : { y: -16, opacity: 0 }}
                  transition={{
                    duration: shouldReduceMotion ? 0.01 : 0.8,
                    delay: shouldReduceMotion ? 0 : 0.22,
                    ease: EASE,
                  }}
                  className="max-w-[54ch] text-base leading-relaxed text-slate-200/95 sm:text-lg"
                >
                  {activeSlide.summary}
                </motion.p>
              </div>
            </motion.div>
          </AnimatePresence>

          {/* Stable Primary & Secondary CTAs (never remounted across slides to preserve focus) */}
          <div className="mt-6 overflow-hidden sm:mt-8">
            <motion.div
              initial={shouldReduceMotion ? false : { y: 36, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{
                duration: shouldReduceMotion ? 0.01 : 0.85,
                delay: shouldReduceMotion ? 0 : 0.34,
                ease: EASE,
              }}
              className="flex flex-wrap items-center gap-3.5 sm:gap-4"
            >
              <a
                href="#programs-explorer"
                className="group inline-flex min-h-[46px] items-center justify-center gap-2 rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] shadow-[0_14px_30px_-10px_rgba(243,153,36,0.55)] transition-all duration-200 hover:bg-[#fbab3d] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#F39924]"
              >
                <span>Explore Programs</span>
                <ArrowRight
                  className="h-4 w-4 transition-transform duration-200 group-hover:translate-x-1"
                  aria-hidden="true"
                />
              </a>

              {typeof onOpenEnquiry === "function" ? (
                <button
                  type="button"
                  onClick={onOpenEnquiry}
                  className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full border border-white/25 bg-[#071A2B]/65 px-6 py-3 text-sm font-semibold text-white backdrop-blur-md transition-all duration-200 hover:border-white/50 hover:bg-white/[0.12] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Talk to an Advisor</span>
                </button>
              ) : (
                <Link
                  to="/contact"
                  className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-full border border-white/25 bg-[#071A2B]/65 px-6 py-3 text-sm font-semibold text-white backdrop-blur-md transition-all duration-200 hover:border-white/50 hover:bg-white/[0.12] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Talk to an Advisor</span>
                </Link>
              )}
            </motion.div>
          </div>
        </div>
      </motion.div>

      {/* Bottom Interactive Career Track Cards & Minimal Controls */}
      <div className="relative z-10 mx-auto w-full max-w-[84rem] px-4 pb-5 sm:px-6 sm:pb-6 lg:px-8">
        {/* Minimal Non-Numeric Slide Progress */}
        <div className="mb-3 flex items-center gap-2" aria-label="Slide progress">
          {HERO_SLIDES.map((slide, index) => {
            const isCurrent = index === activeIndex;
            return (
              <button
                key={slide.id}
                type="button"
                onClick={() => goToSlide(index)}
                aria-label={`Show ${slide.label} slide`}
                aria-current={isCurrent ? "true" : undefined}
                className={`h-1.5 cursor-pointer rounded-full transition-all duration-300 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#F39924] ${
                  isCurrent
                    ? "w-8 bg-[#F39924]"
                    : "w-2.5 bg-white/30 hover:bg-white/55"
                }`}
              />
            );
          })}
        </div>

        {/* Four Horizontal Career Track Cards (No Numbering) */}
        <div
          role="tablist"
          aria-label="Career tracks"
          className="grid grid-cols-1 gap-2.5 sm:grid-cols-2 lg:grid-cols-4 lg:gap-3.5"
        >
          {HERO_SLIDES.map((slide, index) => {
            const Icon = slide.icon;
            const isSelected = index === activeIndex;

            return (
              <button
                key={slide.id}
                ref={(el) => {
                  tabRefs.current[index] = el;
                }}
                id={`hero-tab-${slide.id}`}
                type="button"
                role="tab"
                aria-selected={isSelected}
                aria-controls="hero-track-panel"
                tabIndex={isSelected ? 0 : -1}
                onClick={() => goToSlide(index)}
                onKeyDown={(e) => handleTabKeyDown(e, index)}
                className={`group relative flex min-h-[82px] cursor-pointer flex-col justify-between overflow-hidden rounded-xl border px-4 py-3.5 text-left backdrop-blur-md transition-all duration-300 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#F39924] ${
                  isSelected
                    ? "-translate-y-0.5 border-[#F39924]/80 bg-[#0F2E49]/85 text-white shadow-[0_14px_34px_-12px_rgba(243,153,36,0.45)]"
                    : "border-white/14 bg-[#071A2B]/65 text-slate-300 hover:-translate-y-0.5 hover:border-white/30 hover:bg-[#0F2E49]/60 hover:text-white"
                }`}
              >
                <div className="flex items-center gap-2.5">
                  <span
                    className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border transition-colors ${
                      isSelected
                        ? "border-[#F39924]/45 bg-[#F39924]/15 text-[#F39924]"
                        : "border-white/15 bg-white/[0.06] text-slate-300 group-hover:text-white"
                    }`}
                  >
                    <Icon className="h-4 w-4" aria-hidden="true" />
                  </span>
                  <span className="font-['Sora'] text-sm font-semibold leading-snug">
                    {slide.label}
                  </span>
                </div>

                <p
                  className={`mt-2 line-clamp-2 text-xs leading-relaxed ${
                    isSelected ? "text-slate-200" : "text-slate-400 group-hover:text-slate-300"
                  }`}
                >
                  {slide.cardSummary}
                </p>

                {/* Active Slide Animated 4-Second Progress Line */}
                {isSelected && (
                  <div
                    aria-hidden="true"
                    className="absolute inset-x-0 bottom-0 h-[3px] bg-white/10"
                  >
                    {isAutoPlaying ? (
                      <motion.div
                        key={`progress-${activeIndex}`}
                        initial={{ scaleX: 0 }}
                        animate={{ scaleX: 1 }}
                        transition={{
                          duration: SLIDE_INTERVAL_MS / 1000,
                          ease: "linear",
                        }}
                        style={{ transformOrigin: "left" }}
                        className="h-full w-full bg-[#F39924]"
                      />
                    ) : (
                      <div className="h-full w-full bg-[#F39924]" />
                    )}
                  </div>
                )}
              </button>
            );
          })}
        </div>

        {/* Minimal Scroll to Explore Indicator */}
        <div className="mt-3.5 flex justify-center">
          <button
            type="button"
            onClick={handleScrollExplore}
            className="inline-flex cursor-pointer items-center gap-2 rounded-full px-3 py-1 text-[11px] font-medium tracking-[0.2em] text-slate-300 uppercase transition-colors hover:text-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#F39924]"
          >
            <span>Scroll to Explore</span>
            <ArrowDown className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
          </button>
        </div>
      </div>
    </section>
  );
}
