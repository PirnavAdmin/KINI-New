import { useRef, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  BookOpen,
  Briefcase,
  CheckCircle2,
  Code2,
  FolderGit2,
  Layers,
  MessageSquare,
  Target,
  Users2,
} from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const STEPS = [
  {
    num: "01",
    icon: BookOpen,
    title: "Build strong foundations",
    description:
      "Start from core concepts and practical mental models so every advanced skill rests on real understanding.",
    tag: "Core Clarity",
    visualLabel: "Structured Knowledge Blocks",
  },
  {
    num: "02",
    icon: Users2,
    title: "Learn with people, not just videos",
    description:
      "Interactive sessions, peer collaboration and direct mentor feedback keep momentum high and doubts resolved.",
    tag: "Human Mentorship",
    visualLabel: "Mentor & Peer Feedback Loop",
  },
  {
    num: "03",
    icon: Code2,
    title: "Practice through real projects",
    description:
      "Apply concepts to real-world exercises and structured builds that reflect actual industry workflows.",
    tag: "Applied Craft",
    visualLabel: "Project Development Workflow",
  },
  {
    num: "04",
    icon: Target,
    title: "Prepare with confidence for your next opportunity",
    description:
      "Structured career preparation, portfolio readiness and interview guidance bridge learning to outcomes.",
    tag: "Career Readiness",
    visualLabel: "Portfolio & Career Readiness",
  },
];

const EASE = [0.22, 1, 0.36, 1];

function StepIllustration({ stepIndex, isDark, shouldReduceMotion }) {
  const cardSurface = isDark
    ? "border-white/10 bg-[#0F2E49] text-white"
    : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]";
  const innerSurface = isDark
    ? "border-white/10 bg-[#071A2B]/80 text-slate-200"
    : "border-[#E2E8F0] bg-white text-[#0F172A]";
  const mutedText = isDark ? "text-slate-300" : "text-[#475569]";

  if (stepIndex === 0) {
    const blocks = [
      { label: "01. Core Concepts", sub: "First-principles fundamentals" },
      { label: "02. Mental Models", sub: "How systems fit together" },
      { label: "03. Guided Application", sub: "Structured hands-on checks" },
    ];
    return (
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <span className="inline-flex items-center gap-2 font-mono text-xs uppercase tracking-[0.14em] text-[#F39924]">
            <Layers className="h-4 w-4" aria-hidden="true" />
            Foundation Architecture
          </span>
          <span className={`font-mono text-xs ${mutedText}`}>Step 01 / 04</span>
        </div>

        <div className="relative space-y-3 pt-2">
          {blocks.map((block, i) => (
            <motion.div
              key={block.label}
              initial={shouldReduceMotion ? false : { opacity: 0, x: -12 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ duration: 0.35, delay: shouldReduceMotion ? 0 : i * 0.08, ease: EASE }}
              className={`flex items-center justify-between rounded-xl border px-4 py-3.5 ${innerSurface}`}
            >
              <div>
                <p className="font-display text-sm font-bold">{block.label}</p>
                <p className={`mt-0.5 text-xs ${mutedText}`}>{block.sub}</p>
              </div>
              <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
            </motion.div>
          ))}
        </div>

        <svg viewBox="0 0 360 36" fill="none" className="h-8 w-full" aria-hidden="true">
          <line x1="16" y1="18" x2="344" y2="18" stroke={isDark ? "rgba(255,255,255,0.12)" : "#E2E8F0"} strokeWidth="2" />
          <motion.line
            x1="16"
            y1="18"
            x2="344"
            y2="18"
            stroke="#F39924"
            strokeWidth="2.5"
            strokeLinecap="round"
            initial={shouldReduceMotion ? false : { pathLength: 0 }}
            animate={{ pathLength: 1 }}
            transition={{ duration: 0.8, ease: EASE }}
          />
          <circle cx="16" cy="18" r="4" fill="#F39924" />
          <circle cx="180" cy="18" r="4" fill="#F39924" />
          <circle cx="344" cy="18" r="5" fill="#F39924" />
        </svg>
      </div>
    );
  }

  if (stepIndex === 1) {
    return (
      <div className="space-y-5">
        <div className="flex items-center justify-between">
          <span className="inline-flex items-center gap-2 font-mono text-xs uppercase tracking-[0.14em] text-[#F39924]">
            <MessageSquare className="h-4 w-4" aria-hidden="true" />
            Live Collaboration Network
          </span>
          <span className={`font-mono text-xs ${mutedText}`}>Step 02 / 04</span>
        </div>

        {/* Animated Beam SVG between Student, Mentor, and Peer Cohort */}
        <div className={`rounded-2xl border p-5 ${innerSurface}`}>
          <svg viewBox="0 0 360 150" fill="none" className="w-full" aria-hidden="true">
            <motion.path
              d="M 65 75 C 120 26, 240 26, 295 75"
              stroke="#F39924"
              strokeWidth="2"
              strokeDasharray="5 5"
              initial={shouldReduceMotion ? false : { pathLength: 0 }}
              animate={{ pathLength: 1 }}
              transition={{ duration: 0.85, ease: EASE }}
            />
            <motion.path
              d="M 65 75 C 120 124, 240 124, 295 75"
              stroke={isDark ? "#93C5FD" : "#133B5D"}
              strokeWidth="2"
              initial={shouldReduceMotion ? false : { pathLength: 0 }}
              animate={{ pathLength: 1 }}
              transition={{ duration: 0.85, delay: shouldReduceMotion ? 0 : 0.12, ease: EASE }}
            />
            {/* Nodes */}
            <rect x="14" y="54" width="102" height="42" rx="12" fill={isDark ? "#0F2E49" : "#FAF9F6"} stroke="#F39924" strokeWidth="1.5" />
            <text x="65" y="79" textAnchor="middle" fill={isDark ? "#FFFFFF" : "#0F172A"} fontSize="12" fontWeight="700">
              Learner
            </text>

            <rect x="134" y="12" width="92" height="32" rx="10" fill="#F39924" />
            <text x="180" y="32" textAnchor="middle" fill="#071A2B" fontSize="11" fontWeight="700">
              Live Mentor
            </text>

            <rect x="244" y="54" width="102" height="42" rx="12" fill={isDark ? "#0F2E49" : "#FAF9F6"} stroke={isDark ? "rgba(255,255,255,0.2)" : "#CBD5E1"} strokeWidth="1.5" />
            <text x="295" y="79" textAnchor="middle" fill={isDark ? "#FFFFFF" : "#0F172A"} fontSize="12" fontWeight="700">
              Peer Cohort
            </text>

            <rect x="128" y="106" width="104" height="30" rx="10" fill={isDark ? "#133B5D" : "#071A2B"} />
            <text x="180" y="125" textAnchor="middle" fill="#FFFFFF" fontSize="11" fontWeight="600">
              Doubt Resolution
            </text>
          </svg>
        </div>

        <p className={`text-xs leading-relaxed ${mutedText}`}>
          Direct mentor checkpoints and interactive peer discussions ensure concepts stick
          before moving forward.
        </p>
      </div>
    );
  }

  if (stepIndex === 2) {
    const stages = ["01 Spec", "02 Build", "03 Review", "04 Ship"];
    return (
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <span className="inline-flex items-center gap-2 font-mono text-xs uppercase tracking-[0.14em] text-[#F39924]">
            <FolderGit2 className="h-4 w-4" aria-hidden="true" />
            Applied Build Pipeline
          </span>
          <span className={`font-mono text-xs ${mutedText}`}>Step 03 / 04</span>
        </div>

        {/* Lightweight Code / Workflow Panel */}
        <div className="overflow-hidden rounded-2xl border border-white/10 bg-[#071A2B] p-4 text-slate-200">
          <div className="flex items-center gap-1.5 border-b border-white/10 pb-3">
            <span className="h-2.5 w-2.5 rounded-full bg-rose-400/80" />
            <span className="h-2.5 w-2.5 rounded-full bg-[#F39924]" />
            <span className="h-2.5 w-2.5 rounded-full bg-emerald-400/80" />
            <span className="ml-2 font-mono text-[11px] text-slate-400">
              project-workflow.ts
            </span>
          </div>
          <div className="mt-3 space-y-2 font-mono text-xs">
            <p className="text-slate-400">// Structured real-world implementation</p>
            <p>
              <span className="text-[#F39924]">const</span> project ={" "}
              <span className="text-emerald-300">buildFromBrief</span>(industrySpec);
            </p>
            <p>
              <span className="text-[#F39924]">await</span> mentorReview(project.architecture);
            </p>
          </div>
        </div>

        <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-4">
          {stages.map((stage, idx) => (
            <motion.div
              key={stage}
              initial={shouldReduceMotion ? false : { opacity: 0, y: 8 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.3, delay: shouldReduceMotion ? 0 : idx * 0.06, ease: EASE }}
              className={`rounded-xl border px-3 py-2.5 text-center font-mono text-xs font-semibold ${innerSurface}`}
            >
              {stage}
            </motion.div>
          ))}
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <span className="inline-flex items-center gap-2 font-mono text-xs uppercase tracking-[0.14em] text-[#F39924]">
          <Briefcase className="h-4 w-4" aria-hidden="true" />
          Career Readiness Bridge
        </span>
        <span className={`font-mono text-xs ${mutedText}`}>Step 04 / 04</span>
      </div>

      <div className="grid gap-3 sm:grid-cols-3">
        {[
          { title: "Verified Skills", desc: "Applied project proof" },
          { title: "Portfolio", desc: "Documented real work" },
          { title: "Interviews", desc: "Guided mock prep" },
        ].map((item, idx) => (
          <motion.div
            key={item.title}
            initial={shouldReduceMotion ? false : { opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.35, delay: shouldReduceMotion ? 0 : idx * 0.08, ease: EASE }}
            className={`rounded-xl border p-4 ${innerSurface}`}
          >
            <p className="font-display text-sm font-bold">{item.title}</p>
            <p className={`mt-1 text-xs ${mutedText}`}>{item.desc}</p>
          </motion.div>
        ))}
      </div>

      <div className={`flex items-center justify-between rounded-xl border px-4 py-3.5 ${cardSurface}`}>
        <span className="text-xs font-semibold sm:text-sm">
          Ready for real hiring conversations
        </span>
        <span className="rounded-full bg-[#F39924] px-3 py-1 font-mono text-[11px] font-bold text-[#071A2B]">
          Outcome Ready
        </span>
      </div>
    </div>
  );
}

export default function OurApproach() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [activeIndex, setActiveIndex] = useState(0);
  const buttonRefs = useRef([]);

  const handleKeyDown = (event, idx) => {
    let next = null;
    if (event.key === "ArrowDown" || event.key === "ArrowRight") {
      next = (idx + 1) % STEPS.length;
    } else if (event.key === "ArrowUp" || event.key === "ArrowLeft") {
      next = (idx - 1 + STEPS.length) % STEPS.length;
    } else if (event.key === "Home") {
      next = 0;
    } else if (event.key === "End") {
      next = STEPS.length - 1;
    }
    if (next !== null) {
      event.preventDefault();
      setActiveIndex(next);
      buttonRefs.current[next]?.focus();
    }
  };

  const activeStep = STEPS[activeIndex];

  return (
    <section
      aria-labelledby="about-approach-heading"
      className={`border-t transition-colors duration-300 ${
        isDark
          ? "border-white/10 bg-[#071A2B] text-white"
          : "border-[#E2E8F0] bg-white text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 py-14 sm:px-6 sm:py-20 lg:px-8">
        {/* Header */}
        <div className="grid gap-4 lg:grid-cols-12 lg:items-end">
          <div className="lg:col-span-7">
            <p
              className={`font-mono text-xs font-semibold uppercase tracking-[0.2em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Our Approach
            </p>
            <h2
              id="about-approach-heading"
              className="mt-2.5 font-display text-3xl font-bold tracking-tight sm:text-4xl lg:text-[2.6rem] lg:leading-[1.12]"
            >
              A structured path from{" "}
              <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>
                clarity to capability.
              </span>
            </h2>
          </div>

          <div className="lg:col-span-5 lg:text-right">
            <p
              className={`text-sm leading-relaxed sm:text-base ${
                isDark ? "text-slate-300" : "text-[#475569]"
              }`}
            >
              Four connected stages designed to turn passive learners into confident,
              job-ready practitioners.
            </p>
          </div>
        </div>

        {/* 5 / 7 Interactive Process Showcase */}
        <div className="mt-10 grid gap-8 lg:grid-cols-12 lg:items-stretch lg:gap-10">
          {/* Left 5 cols: 4 Numbered Learning Principles */}
          <div
            role="tablist"
            aria-label="Our Approach learning principles"
            className="flex flex-col justify-between gap-3 lg:col-span-5"
          >
            {STEPS.map((step, idx) => {
              const Icon = step.icon;
              const isActive = idx === activeIndex;

              return (
                <button
                  key={step.num}
                  ref={(el) => {
                    buttonRefs.current[idx] = el;
                  }}
                  id={`approach-tab-${step.num}`}
                  type="button"
                  role="tab"
                  aria-selected={isActive}
                  aria-controls="approach-showcase-panel"
                  tabIndex={isActive ? 0 : -1}
                  onClick={() => setActiveIndex(idx)}
                  onKeyDown={(e) => handleKeyDown(e, idx)}
                  className={`group flex min-h-[44px] w-full items-start gap-4 rounded-2xl border p-4 text-left transition-all duration-200 sm:p-5 ${
                    isActive
                      ? isDark
                        ? "border-[#F39924]/60 bg-[#0F2E49] shadow-[0_12px_30px_rgba(0,0,0,0.28)]"
                        : "border-[#F39924] bg-[#FAF9F6] shadow-[0_10px_28px_rgba(15,23,42,0.06)]"
                      : isDark
                      ? "border-white/10 bg-[#0B2237]/60 hover:border-white/25"
                      : "border-[#E2E8F0] bg-white hover:border-slate-300"
                  }`}
                >
                  <span
                    className={`mt-0.5 flex h-11 w-11 shrink-0 items-center justify-center rounded-xl transition-colors duration-200 ${
                      isActive
                        ? "bg-[#F39924] text-[#071A2B]"
                        : isDark
                        ? "bg-white/5 text-[#F39924]"
                        : "bg-[#FAF9F6] text-[#133B5D] border border-[#E2E8F0]"
                    }`}
                  >
                    <Icon className="h-5 w-5" aria-hidden="true" />
                  </span>

                  <div className="min-w-0 flex-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <span
                        className={`font-mono text-xs font-bold tracking-[0.14em] ${
                          isActive
                            ? isDark
                              ? "text-[#F39924]"
                              : "text-[#B6630F]"
                            : isDark
                            ? "text-slate-400"
                            : "text-slate-500"
                        }`}
                      >
                        STEP {step.num}
                      </span>
                      <span
                        className={`rounded-full border px-2 py-0.5 font-mono text-[10px] uppercase tracking-[0.12em] ${
                          isDark
                            ? "border-white/10 bg-white/5 text-slate-300"
                            : "border-[#E2E8F0] bg-white text-[#475569]"
                        }`}
                      >
                        {step.tag}
                      </span>
                    </div>

                    <h3 className="mt-1.5 font-display text-base font-bold leading-snug sm:text-lg">
                      {step.title}
                    </h3>
                    <p
                      className={`mt-1 text-sm leading-relaxed ${
                        isDark ? "text-slate-300" : "text-[#475569]"
                      }`}
                    >
                      {step.description}
                    </p>
                  </div>
                </button>
              );
            })}
          </div>

          {/* Right 7 cols: Synchronized Educational Illustration Stage */}
          <div
            id="approach-showcase-panel"
            role="tabpanel"
            aria-labelledby={`approach-tab-${activeStep.num}`}
            className={`flex flex-col justify-between rounded-3xl border p-6 sm:p-8 lg:col-span-7 ${
              isDark
                ? "border-white/10 bg-[#0B2237] shadow-[0_20px_50px_rgba(0,0,0,0.3)]"
                : "border-[#E2E8F0] bg-[#FAF9F6] shadow-[0_18px_46px_rgba(15,23,42,0.05)]"
            }`}
          >
            <div className="mb-6 flex flex-wrap items-center justify-between gap-2 border-b border-current/10 pb-4">
              <div>
                <p
                  className={`font-mono text-[11px] font-semibold uppercase tracking-[0.16em] ${
                    isDark ? "text-[#F39924]" : "text-[#B6630F]"
                  }`}
                >
                  {activeStep.visualLabel}
                </p>
                <p className="mt-1 font-display text-xl font-bold sm:text-2xl">
                  {activeStep.title}
                </p>
              </div>
              <span
                className={`rounded-full border px-3 py-1 font-mono text-xs font-semibold ${
                  isDark
                    ? "border-white/10 bg-[#071A2B] text-slate-200"
                    : "border-[#E2E8F0] bg-white text-[#0F172A]"
                }`}
              >
                {activeStep.tag}
              </span>
            </div>

            <div className="flex-1">
              <AnimatePresence mode="wait">
                <motion.div
                  key={activeStep.num}
                  initial={shouldReduceMotion ? false : { opacity: 0, y: 10 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={shouldReduceMotion ? undefined : { opacity: 0, y: -10 }}
                  transition={{ duration: 0.24, ease: EASE }}
                >
                  <StepIllustration
                    stepIndex={activeIndex}
                    isDark={isDark}
                    shouldReduceMotion={shouldReduceMotion}
                  />
                </motion.div>
              </AnimatePresence>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
