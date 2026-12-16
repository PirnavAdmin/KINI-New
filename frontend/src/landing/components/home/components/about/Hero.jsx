import { useRef, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { BookOpen, Briefcase, Code2, Globe, Sparkles, Users } from "lucide-react";

const HERO_SLIDES = [
  {
    id: "people-first",
    tabLabel: "People-First Learning",
    headline: "People-first learning, built for real outcomes.",
    paragraph:
      "Kini helps students build real skills through live projects, mentorship, and a curriculum that mirrors the industry — not just the classroom.",
    activeNodes: ["live-learning", "mentorship"],
  },
  {
    id: "practical-training",
    tabLabel: "Practical Training",
    headline: "Practical training, not just theory.",
    paragraph:
      "Every program is built around real project work and mentorship from people who've done the job — not just taught it.",
    activeNodes: ["real-projects", "live-learning"],
  },
  {
    id: "end-to-end-support",
    tabLabel: "End-to-End Support",
    headline: "A team that stays involved the whole way.",
    paragraph:
      "From curriculum to mentorship to placement support, we're with you from day one to your first offer.",
    activeNodes: ["career-support", "mentorship"],
  },
];

const ECOSYSTEM_NODES = [
  {
    id: "live-learning",
    label: "Live Learning",
    icon: BookOpen,
    posClass: "left-1/2 top-2.5 -translate-x-1/2 sm:top-4 sm:min-w-[144px] sm:justify-center",
    lineTo: { x2: 230, y2: 36 },
  },
  {
    id: "mentorship",
    label: "Mentorship",
    icon: Users,
    posClass: "right-0 top-1/2 -translate-y-1/2 sm:right-2 sm:min-w-[138px] sm:justify-center",
    lineTo: { x2: 384, y2: 140 },
  },
  {
    id: "real-projects",
    label: "Real Projects",
    icon: Code2,
    posClass: "bottom-2.5 left-1/2 -translate-x-1/2 sm:bottom-4 sm:min-w-[144px] sm:justify-center",
    lineTo: { x2: 230, y2: 244 },
  },
  {
    id: "career-support",
    label: "Career Support",
    icon: Briefcase,
    posClass: "left-0 top-1/2 -translate-y-1/2 sm:left-2 sm:min-w-[138px] sm:justify-center",
    lineTo: { x2: 76, y2: 140 },
  },
];

const INFO_POINTS = [
  {
    icon: Globe,
    text: "Kini team focused on practical, industry-aligned training",
  },
  {
    icon: Users,
    text: "Mentors and career coaches for hands-on, ongoing support",
  },
];

const EASE = [0.22, 1, 0.36, 1];

export default function AboutHero() {
  const [activeSlide, setActiveSlide] = useState(0);
  const shouldReduceMotion = useReducedMotion();
  const tabRefs = useRef([]);
  const slide = HERO_SLIDES[activeSlide];

  const handleTabKeyDown = (e, index) => {
    let nextIndex = null;
    if (e.key === "ArrowRight") nextIndex = (index + 1) % HERO_SLIDES.length;
    else if (e.key === "ArrowLeft") nextIndex = (index - 1 + HERO_SLIDES.length) % HERO_SLIDES.length;
    else if (e.key === "Home") nextIndex = 0;
    else if (e.key === "End") nextIndex = HERO_SLIDES.length - 1;

    if (nextIndex !== null) {
      e.preventDefault();
      setActiveSlide(nextIndex);
      tabRefs.current[nextIndex]?.focus();
    }
  };

  return (
    <section
      aria-labelledby="about-hero-heading"
      className="relative overflow-x-clip bg-[#071A2B] text-white"
    >
      {/* Distinctive radial constellation glow (avoids repeating Home Hero grid) */}
      <div
        className="pointer-events-none absolute inset-0"
        aria-hidden="true"
        style={{
          backgroundImage:
            "radial-gradient(circle at 75% 38%, rgba(243, 153, 36, 0.12), transparent 44%), radial-gradient(circle at 20% 70%, rgba(19, 59, 93, 0.45), transparent 52%)",
        }}
      />

      <div className="relative mx-auto grid w-full max-w-[1400px] grid-cols-1 items-center gap-10 px-4 py-10 sm:px-6 sm:py-14 lg:grid-cols-12 lg:gap-12 lg:px-8 lg:py-16">
        {/* LEFT (6 cols): Editorial Story Selector + Preserved Copy */}
        <div className="lg:col-span-6">
          <p className="font-mono text-xs font-medium uppercase tracking-[0.2em] text-[#F39924]">
            About Kini Edx Hub
          </p>

          {/* Editorial Underline Tabs (distinct from Home Hero pill buttons) */}
          <div
            className="mt-5 flex flex-wrap gap-x-5 gap-y-2 border-b border-white/12"
            role="tablist"
            aria-label="About KINI story focus"
          >
            {HERO_SLIDES.map((item, idx) => {
              const isSelected = idx === activeSlide;
              return (
                <button
                  key={item.id}
                  ref={(el) => {
                    tabRefs.current[idx] = el;
                  }}
                  type="button"
                  role="tab"
                  id={`about-hero-tab-${item.id}`}
                  aria-selected={isSelected}
                  aria-controls="about-hero-panel"
                  tabIndex={isSelected ? 0 : -1}
                  onClick={() => setActiveSlide(idx)}
                  onKeyDown={(e) => handleTabKeyDown(e, idx)}
                  className={`relative min-h-[44px] pb-3 pt-2 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:text-sm ${
                    isSelected ? "text-[#F39924]" : "text-slate-300 hover:text-white"
                  }`}
                >
                  <span>
                    0{idx + 1}. {item.tabLabel}
                  </span>
                  {isSelected && (
                    <motion.span
                      layoutId={shouldReduceMotion ? undefined : "about-hero-tab-line"}
                      transition={{ type: "spring", stiffness: 380, damping: 32 }}
                      className="absolute inset-x-0 bottom-0 h-[2px] rounded-full bg-[#F39924]"
                      aria-hidden="true"
                    />
                  )}
                </button>
              );
            })}
          </div>

          <div
            id="about-hero-panel"
            role="tabpanel"
            aria-labelledby={`about-hero-tab-${slide.id}`}
            className="mt-6 min-h-[168px] sm:min-h-[180px]"
          >
            <AnimatePresence mode="wait">
              <motion.div
                key={slide.id}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 8 }}
                animate={{ opacity: 1, y: 0 }}
                exit={shouldReduceMotion ? undefined : { opacity: 0, y: -6 }}
                transition={{ duration: 0.25, ease: EASE }}
              >
                <h1
                  id="about-hero-heading"
                  className="max-w-[660px] font-display text-3xl font-bold leading-[1.1] tracking-[-0.025em] text-white sm:text-5xl lg:text-[3.25rem]"
                  style={{ textWrap: "balance" }}
                >
                  {slide.headline}
                </h1>

                <p
                  className="mt-4 max-w-[560px] text-base leading-relaxed text-slate-300 sm:text-lg"
                  style={{ textWrap: "pretty" }}
                >
                  {slide.paragraph}
                </p>
              </motion.div>
            </AnimatePresence>
          </div>

          {/* Preserved Support Callouts */}
          <div className="mt-6 grid grid-cols-1 gap-3 sm:grid-cols-2">
            {INFO_POINTS.map((point) => {
              const Icon = point.icon;
              return (
                <div
                  key={point.text}
                  className="flex items-start gap-3 rounded-xl border border-white/10 bg-[#0F2E49]/80 px-4 py-3"
                >
                  <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#F39924]/15 text-[#F39924]">
                    <Icon className="h-4 w-4" aria-hidden="true" />
                  </span>
                  <p className="text-xs font-medium leading-relaxed text-slate-200">
                    {point.text}
                  </p>
                </div>
              );
            })}
          </div>
        </div>

        {/* RIGHT (6 cols): Interactive Education Ecosystem Orbital Visual (Magic UI Orbiting Circles + Animated Beam pattern) */}
        <div className="lg:col-span-6">
          <div className="relative overflow-hidden rounded-3xl border border-white/12 bg-[#0F2E49] p-4 shadow-2xl sm:p-7">
            <div className="flex flex-wrap items-center justify-between gap-x-2 gap-y-1 border-b border-white/10 pb-3">
              <span className="font-mono text-[11px] uppercase tracking-[0.16em] text-[#F39924]">
                KINI Learning Ecosystem
              </span>
              <span className="font-mono text-[11px] text-slate-300">
                {slide.tabLabel}
              </span>
            </div>

            {/* Mobile (<640px): Overlap-free Hub + 2x2 Connected Node Grid */}
            <div className="mt-4 space-y-3 sm:hidden">
              <div className="mx-auto flex h-16 w-16 flex-col items-center justify-center rounded-full border-2 border-[#F39924] bg-[#071A2B] text-center shadow-lg">
                <Sparkles className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                <span className="mt-0.5 font-display text-xs font-bold tracking-tight text-white">
                  KINI
                </span>
              </div>
              <div className="grid grid-cols-2 gap-2">
                {ECOSYSTEM_NODES.map((node) => {
                  const Icon = node.icon;
                  const isHighlighted = slide.activeNodes.includes(node.id);
                  return (
                    <div
                      key={node.id}
                      className={`flex min-h-[40px] items-center justify-center gap-1.5 rounded-xl border px-2 py-2 text-[11px] font-semibold leading-tight shadow-sm transition-all duration-300 ${
                        isHighlighted
                          ? "border-[#F39924] bg-[#F39924] text-[#071A2B]"
                          : "border-white/15 bg-[#071A2B] text-slate-200"
                      }`}
                    >
                      <Icon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
                      <span className="text-center leading-tight">{node.label}</span>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Tablet & Desktop (>=640px): Symmetrical Orbital Ecosystem */}
            <div className="relative mx-auto mt-4 hidden h-[280px] w-full max-w-[460px] sm:block">
              {/* Orbit Rings & Animated Beams SVG */}
              <svg
                viewBox="0 0 460 280"
                preserveAspectRatio="none"
                className="pointer-events-none absolute inset-0 h-full w-full"
                aria-hidden="true"
              >
                <ellipse
                  cx="230"
                  cy="140"
                  rx="154"
                  ry="104"
                  fill="none"
                  stroke="rgba(255,255,255,0.10)"
                  strokeWidth="1"
                  strokeDasharray="4 4"
                />
                <circle
                  cx="230"
                  cy="140"
                  r="68"
                  fill="none"
                  stroke="rgba(243,153,36,0.22)"
                  strokeWidth="1"
                />

                {ECOSYSTEM_NODES.map((node, i) => {
                  const isHighlighted = slide.activeNodes.includes(node.id);
                  return (
                    <g key={node.id}>
                      <line
                        x1="230"
                        y1="140"
                        x2={node.lineTo.x2}
                        y2={node.lineTo.y2}
                        stroke={isHighlighted ? "rgba(243,153,36,0.65)" : "rgba(255,255,255,0.12)"}
                        strokeWidth={isHighlighted ? "2" : "1.2"}
                      />
                      {!shouldReduceMotion && isHighlighted && (
                        <motion.circle
                          r="3.2"
                          fill="#F39924"
                          initial={{ cx: 230, cy: 140 }}
                          animate={{
                            cx: [230, node.lineTo.x2],
                            cy: [140, node.lineTo.y2],
                          }}
                          transition={{
                            duration: 1.6,
                            delay: i * 0.25,
                            repeat: Infinity,
                            ease: "easeInOut",
                          }}
                        />
                      )}
                    </g>
                  );
                })}
              </svg>

              {/* Center KINI Hub */}
              <div className="absolute left-1/2 top-1/2 z-10 flex h-[72px] w-[72px] -translate-x-1/2 -translate-y-1/2 flex-col items-center justify-center rounded-full border-2 border-[#F39924] bg-[#071A2B] text-center shadow-lg sm:h-24 sm:w-24">
                <Sparkles className="h-4 w-4 text-[#F39924] sm:h-5 sm:w-5" aria-hidden="true" />
                <span className="mt-0.5 font-display text-xs font-bold tracking-tight text-white sm:mt-1 sm:text-sm">
                  KINI
                </span>
                <span className="font-mono text-[8px] uppercase tracking-widest text-slate-300 sm:text-[9px]">
                  Edx Hub
                </span>
              </div>

              {/* 4 Connected Ecosystem Nodes */}
              {ECOSYSTEM_NODES.map((node) => {
                const Icon = node.icon;
                const isHighlighted = slide.activeNodes.includes(node.id);
                return (
                  <div
                    key={node.id}
                    className={`absolute z-10 flex items-center gap-1.5 rounded-full border px-2.5 py-1.5 text-[11px] font-semibold shadow-md transition-all duration-300 sm:gap-2 sm:px-3.5 sm:py-2 sm:text-xs ${node.posClass} ${
                      isHighlighted
                        ? "border-[#F39924] bg-[#F39924] text-[#071A2B] scale-105"
                        : "border-white/15 bg-[#071A2B] text-slate-200"
                    }`}
                  >
                    <Icon className="h-3 w-3 shrink-0 sm:h-3.5 sm:w-3.5" aria-hidden="true" />
                    <span className="whitespace-nowrap">{node.label}</span>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
