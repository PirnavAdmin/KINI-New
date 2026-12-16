import { useCallback, useEffect, useRef, useState } from "react";
import { motion, useReducedMotion } from "framer-motion";
import { BookOpen, Building2, CheckCircle2, LayoutDashboard, Pause, Play } from "lucide-react";

const PLATFORM_TABS = [
  {
    id: "student-dashboard",
    label: "Student Dashboard",
    icon: LayoutDashboard,
    image: "/assets/StudentBanners/dashboardBanner.webp",
    alt: "KINI Student Dashboard workspace preview",
    title: "Unified Learning & Cohort Workspace",
    description:
      "Students track live class schedules, assignments, attendance, and upcoming assessments from one focused portal.",
    capabilities: [
      "Live class schedule & session access",
      "Course materials & recorded session library",
      "Real-time assessment and attendance tracking",
    ],
  },
  {
    id: "student-progress",
    label: "Courses & Progress",
    icon: BookOpen,
    image: "/assets/StudentBanners/progressBanner.webp",
    alt: "KINI Student Progress and Course Tracking preview",
    title: "Structured Milestone & Certificate Tracking",
    description:
      "Monitor module completion, coding assessments, and earned credentials across your active learning tracks.",
    capabilities: [
      "Module-by-module completion visibility",
      "Integrated coding and technical assessments",
      "Verified completion certificates",
    ],
  },
  {
    id: "organization-portal",
    label: "Organization Portal",
    icon: Building2,
    image: "/assets/Org/web/org-students-management.webp",
    alt: "KINI Organization Portal student management preview",
    title: "Corporate & Academic Cohort Management",
    description:
      "Organizations and HR teams oversee batches, enrollments, trainer schedules, and learner progress at scale.",
    capabilities: [
      "Centralized batch and student enrollment workflows",
      "Trainer and syllabus coordination",
      "Attendance and outcome visibility across cohorts",
    ],
  },
];

const SLIDE_MS = 5000; // how long each view stays before the next one
const TRANSITION_MS = 550;
const SHIFT_PX = 32; // horizontal travel of the slide-and-fade

export default function PlatformPreview() {
  const [index, setIndex] = useState(0);
  const [prevIndex, setPrevIndex] = useState(null);
  const [direction, setDirection] = useState(1); // 1: next comes in from the right, -1: from the left
  const [cycle, setCycle] = useState(0); // restarts the progress bar when the same tab is chosen again
  const shouldReduceMotion = useReducedMotion();
  // Autoplay is on unless the visitor paused it; with reduced motion it starts paused (the play button turns it on).
  const [userPaused, setUserPaused] = useState(() =>
    typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches,
  );
  const [hovering, setHovering] = useState(false);
  const [inView, setInView] = useState(false);
  const sectionRef = useRef(null);
  const tabRefs = useRef([]);
  const touchRef = useRef(null);
  const running = !userPaused && !hovering && inView;

  // One place changes the slide; every change restarts the 5 s progress bar (and so the timer).
  const goTo = useCallback((next, dir) => {
    const target = ((next % PLATFORM_TABS.length) + PLATFORM_TABS.length) % PLATFORM_TABS.length;
    setIndex((current) => {
      if (current !== target) setPrevIndex(current);
      return target;
    });
    setDirection(dir ?? 1);
    setCycle((c) => c + 1);
  }, []);
  const goNext = useCallback(() => goTo(index + 1, 1), [goTo, index]);
  const goPrev = useCallback(() => goTo(index - 1, -1), [goTo, index]);
  const select = (target) => goTo(target, target >= index ? 1 : -1);

  // The timer: one timeout at a time, for the time left on the current view. Pausing keeps the time left;
  // any change of view starts a fresh 5 s. (The progress bar only shows it; the app's reduced-motion CSS may
  // shorten animations, so it must not drive the timing.)
  const remainingRef = useRef(SLIDE_MS);
  const goNextRef = useRef(goNext);
  useEffect(() => {
    goNextRef.current = goNext;
  }, [goNext]);
  useEffect(() => {
    remainingRef.current = SLIDE_MS;
  }, [index, cycle]);
  useEffect(() => {
    if (!running) return undefined;
    const startedAt = performance.now();
    const timer = window.setTimeout(() => goNextRef.current(), remainingRef.current);
    return () => {
      window.clearTimeout(timer);
      remainingRef.current = Math.max(0, remainingRef.current - (performance.now() - startedAt));
    };
  }, [running, index, cycle]);

  // Autoplay only while the section is on screen.
  useEffect(() => {
    const node = sectionRef.current;
    if (!node || typeof IntersectionObserver === "undefined") {
      setInView(true);
      return undefined;
    }
    const observer = new IntersectionObserver(([entry]) => setInView(entry.isIntersecting), { threshold: 0.25 });
    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  const handleTabKeyDown = (e, tabIndex) => {
    let nextIndex = null;
    if (e.key === "ArrowRight") nextIndex = (tabIndex + 1) % PLATFORM_TABS.length;
    else if (e.key === "ArrowLeft") nextIndex = (tabIndex - 1 + PLATFORM_TABS.length) % PLATFORM_TABS.length;
    else if (e.key === "Home") nextIndex = 0;
    else if (e.key === "End") nextIndex = PLATFORM_TABS.length - 1;

    if (nextIndex !== null) {
      e.preventDefault();
      select(nextIndex);
      tabRefs.current[nextIndex]?.focus();
    }
  };

  // Swipe left/right on touch screens.
  const onTouchStart = (e) => {
    const t = e.touches[0];
    touchRef.current = { x: t.clientX, y: t.clientY };
  };
  const onTouchEnd = (e) => {
    const start = touchRef.current;
    touchRef.current = null;
    if (!start) return;
    const t = e.changedTouches[0];
    const dx = t.clientX - start.x;
    const dy = t.clientY - start.y;
    if (Math.abs(dx) < 50 || Math.abs(dx) < Math.abs(dy) * 1.2) return;
    if (dx < 0) goNext();
    else goPrev();
  };

  const activeTab = PLATFORM_TABS[index];
  const slideTransition = shouldReduceMotion
    ? "none"
    : `opacity ${TRANSITION_MS}ms cubic-bezier(0.22, 1, 0.36, 1), transform ${TRANSITION_MS}ms cubic-bezier(0.22, 1, 0.36, 1)`;

  return (
    <section
      ref={sectionRef}
      aria-labelledby="platform-preview-heading"
      className="bg-[#071A2B] py-16 text-white sm:py-20"
    >
      <style>{`
        @keyframes kini-platform-progress { from { transform: scaleX(0); } to { transform: scaleX(1); } }
      `}</style>
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col gap-6 lg:flex-row lg:items-end lg:justify-between">
          <div className="max-w-2xl">
            <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
              Experience the KINI Platform
            </p>
            <h2
              id="platform-preview-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
              style={{ textWrap: "balance" }}
            >
              Built as a complete{" "}
              <span className="text-[#F39924]">learning &amp; training OS</span>
            </h2>
          </div>

          <div
            className="flex flex-wrap gap-2 lg:shrink-0 lg:flex-nowrap"
            role="tablist"
            aria-label="KINI Platform views"
          >
            {PLATFORM_TABS.map((tab, tabIndex) => {
              const Icon = tab.icon;
              const isSelected = tabIndex === index;
              return (
                <button
                  key={tab.id}
                  ref={(el) => {
                    tabRefs.current[tabIndex] = el;
                  }}
                  id={`platform-tab-${tab.id}`}
                  type="button"
                  role="tab"
                  aria-selected={isSelected}
                  aria-controls="platform-preview-panel"
                  tabIndex={isSelected ? 0 : -1}
                  onClick={() => select(tabIndex)}
                  onKeyDown={(e) => handleTabKeyDown(e, tabIndex)}
                  className={`relative inline-flex min-h-[42px] items-center gap-2 whitespace-nowrap rounded-full border px-4 py-2 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:text-sm ${
                    isSelected
                      ? "border-[#F39924] text-[#071A2B]"
                      : "border-white/15 bg-white/[0.05] text-slate-200 hover:border-white/30 hover:bg-white/10"
                  }`}
                >
                  {isSelected && (
                    <motion.span
                      layoutId={shouldReduceMotion ? undefined : "platform-tab-pill"}
                      transition={{ type: "spring", stiffness: 420, damping: 32 }}
                      className="absolute inset-0 rounded-full bg-[#F39924]"
                      aria-hidden="true"
                    />
                  )}
                  <Icon className="relative z-10 h-4 w-4 shrink-0" aria-hidden="true" />
                  <span className="relative z-10">{tab.label}</span>
                </button>
              );
            })}
          </div>
        </div>

        <div
          id="platform-preview-panel"
          role="tabpanel"
          aria-labelledby={`platform-tab-${activeTab.id}`}
          aria-roledescription="carousel"
          className="relative mt-8 overflow-hidden rounded-2xl border border-white/12 bg-[#0F2E49]"
          onMouseEnter={() => setHovering(true)}
          onMouseLeave={() => setHovering(false)}
          onTouchStart={onTouchStart}
          onTouchEnd={onTouchEnd}
        >
          {/* Time left on this view; it pauses with the carousel. */}
          <div className="absolute inset-x-0 top-0 z-10 h-[3px] bg-white/[0.06]" aria-hidden="true">
            <div
              key={`${index}-${cycle}`}
              className="h-full origin-left bg-[#F39924]"
              style={{
                animation: `kini-platform-progress ${SLIDE_MS}ms linear forwards`,
                animationPlayState: running ? "running" : "paused",
              }}
            />
          </div>

          {/* All three views share one grid cell, so the box keeps the tallest view's height (no jumps). */}
          <div className="grid">
            {PLATFORM_TABS.map((tab, slideIndex) => {
              const isActive = slideIndex === index;
              const offset = isActive ? 0 : slideIndex === prevIndex ? -direction * SHIFT_PX : direction * SHIFT_PX;
              return (
                <div
                  key={tab.id}
                  aria-hidden={!isActive}
                  inert={!isActive}
                  className="col-start-1 row-start-1 grid grid-cols-1 items-center gap-8 p-5 sm:p-8 lg:grid-cols-12"
                  style={{
                    opacity: isActive ? 1 : 0,
                    transform: shouldReduceMotion ? "none" : `translateX(${offset}px)`,
                    transition: slideTransition,
                    pointerEvents: isActive ? "auto" : "none",
                  }}
                >
                  <div className="lg:col-span-5">
                    <h3 className="font-display text-2xl font-semibold text-white">{tab.title}</h3>
                    <p className="mt-3 text-sm leading-relaxed text-slate-300 sm:text-base">
                      {tab.description}
                    </p>

                    <ul className="mt-6 space-y-3">
                      {tab.capabilities.map((cap) => (
                        <li key={cap} className="flex items-start gap-2.5 text-sm text-slate-200">
                          <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                          <span>{cap}</span>
                        </li>
                      ))}
                    </ul>
                  </div>

                  <div className="lg:col-span-7">
                    <div className="overflow-hidden rounded-xl border border-white/15 bg-[#071A2B] shadow-2xl">
                      <img
                        src={tab.image}
                        alt={tab.alt}
                        loading="lazy"
                        decoding="async"
                        className="aspect-[16/10] w-full object-cover object-top"
                      />
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        {/* Slide dots and the pause/play control */}
        <div className="mt-5 flex items-center justify-center gap-3">
          <div className="flex items-center gap-1.5">
            {PLATFORM_TABS.map((tab, dotIndex) => {
              const isActive = dotIndex === index;
              return (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => select(dotIndex)}
                  aria-label={`Show ${tab.label} (${dotIndex + 1} of ${PLATFORM_TABS.length})`}
                  aria-current={isActive ? "true" : undefined}
                  className="group flex h-6 items-center justify-center px-0.5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] rounded-full"
                >
                  <span
                    className={`block h-2 rounded-full transition-all duration-300 ${
                      isActive ? "w-6 bg-[#F39924]" : "w-2 bg-white/25 group-hover:bg-white/45"
                    }`}
                  />
                </button>
              );
            })}
          </div>
          <button
            type="button"
            onClick={() => setUserPaused((p) => !p)}
            aria-label={userPaused ? "Play automatic slideshow" : "Pause automatic slideshow"}
            className="inline-flex h-8 w-8 items-center justify-center rounded-full border border-white/15 bg-white/[0.05] text-slate-200 transition-colors hover:border-white/30 hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
          >
            {userPaused ? <Play className="h-3.5 w-3.5" aria-hidden="true" /> : <Pause className="h-3.5 w-3.5" aria-hidden="true" />}
          </button>
        </div>
      </div>
    </section>
  );
}
