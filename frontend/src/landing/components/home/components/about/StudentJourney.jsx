import { useCallback, useEffect, useRef, useState } from "react";
import {
  motion,
  useMotionValueEvent,
  useReducedMotion,
  useScroll,
  useSpring,
} from "framer-motion";
import {
  Award,
  BookOpen,
  Briefcase,
  CheckCircle2,
  ClipboardCheck,
  Code2,
  Compass,
  FileText,
} from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const STAGES = [
  {
    num: "01",
    label: "Learn",
    icon: BookOpen,
    note: "Master core concepts with structured mentor-led sessions.",
    detail:
      "Learners begin by building clear mental models across core technical concepts through structured, mentor-led classes. Instead of memorizing syntax in isolation, every topic is grounded in why it works and how teams use it.",
  },
  {
    num: "02",
    label: "Practice",
    icon: Compass,
    note: "Reinforce fundamentals through guided exercises and feedback.",
    detail:
      "Immediately after each concept, learners apply what they studied through guided exercises and structured practice tasks. Direct mentor feedback clears doubts early so small gaps never compound.",
  },
  {
    num: "03",
    label: "Build",
    icon: Code2,
    note: "Create real-world projects that prove practical capability.",
    detail:
      "Guided exercises scale into complete, real-world projects modeled on industry workflows. Learners plan features, write clean implementations, and debug real edge cases with mentor reviews.",
  },
  {
    num: "04",
    label: "Assess",
    icon: ClipboardCheck,
    note: "Measure skill readiness through structured evaluations.",
    detail:
      "Structured evaluations check practical understanding across concepts and project implementations. Learners receive clear feedback on strengths and focused areas to refine before hiring preparation.",
  },
  {
    num: "05",
    label: "Prepare",
    icon: Briefcase,
    note: "Sharpen interview skills, resume clarity and problem-solving.",
    detail:
      "Dedicated career preparation helps learners articulate their project work clearly through resume reviews, structured problem-solving practice, and guided mock interviews.",
  },
  {
    num: "06",
    label: "Get Placed",
    icon: Award,
    note: "Step into career opportunities with verified confidence.",
    detail:
      "Learners graduate with a documented portfolio of real projects and ongoing placement assistance to connect with relevant roles and present their capability with confidence.",
  },
];

const EASE = [0.22, 1, 0.36, 1];

function StageVisual({ stageIndex, isDark, shouldReduceMotion }) {
  const boxCls = isDark
    ? "border-white/10 bg-[#071A2B]/80 text-white"
    : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]";
  const mutedCls = isDark ? "text-slate-300" : "text-[#475569]";

  if (stageIndex === 0) {
    return (
      <div className={`rounded-2xl border p-4 ${boxCls}`}>
        <div className="flex items-center gap-2 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
          <BookOpen className="h-4 w-4" aria-hidden="true" />
          Mentor-Guided Knowledge Blocks
        </div>
        <div className="mt-3 grid grid-cols-1 gap-2 sm:grid-cols-3">
          {["Core Concepts", "Live Walkthrough", "Clarity Check"].map((item, i) => (
            <motion.div
              key={item}
              initial={shouldReduceMotion ? false : { opacity: 0, y: 6 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.28, delay: shouldReduceMotion ? 0 : i * 0.06, ease: EASE }}
              className={`rounded-xl border p-2.5 text-center text-xs font-semibold ${
                isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"
              }`}
            >
              {item}
            </motion.div>
          ))}
        </div>
      </div>
    );
  }

  if (stageIndex === 1) {
    return (
      <div className={`rounded-2xl border p-4 ${boxCls}`}>
        <div className="flex items-center gap-2 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
          <Compass className="h-4 w-4" aria-hidden="true" />
          Guided Exercises & Feedback
        </div>
        <svg viewBox="0 0 320 68" fill="none" className="mt-2.5 w-full" aria-hidden="true">
          <motion.path
            d="M 46 34 L 154 34 L 274 34"
            stroke="#F39924"
            strokeWidth="2"
            strokeDasharray="4 4"
            initial={shouldReduceMotion ? false : { pathLength: 0 }}
            animate={{ pathLength: 1 }}
            transition={{ duration: 0.65, ease: EASE }}
          />
          <rect x="6" y="16" width="84" height="36" rx="10" fill={isDark ? "#0F2E49" : "#FFFFFF"} stroke="#F39924" strokeWidth="1.5" />
          <text x="48" y="38" textAnchor="middle" fill={isDark ? "#FFFFFF" : "#0F172A"} fontSize="11" fontWeight="700">Task</text>

          <rect x="116" y="16" width="88" height="36" rx="10" fill="#F39924" />
          <text x="160" y="38" textAnchor="middle" fill="#071A2B" fontSize="11" fontWeight="700">Mentor Review</text>

          <rect x="230" y="16" width="84" height="36" rx="10" fill={isDark ? "#0F2E49" : "#FFFFFF"} stroke={isDark ? "rgba(255,255,255,0.2)" : "#CBD5E1"} strokeWidth="1.5" />
          <text x="272" y="38" textAnchor="middle" fill={isDark ? "#FFFFFF" : "#0F172A"} fontSize="11" fontWeight="700">Mastery</text>
        </svg>
      </div>
    );
  }

  if (stageIndex === 2) {
    return (
      <div className="rounded-2xl border border-white/10 bg-[#071A2B] p-4 text-slate-200">
        <div className="flex items-center justify-between border-b border-white/10 pb-2">
          <span className="font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
            Project Workspace
          </span>
          <span className="font-mono text-[10px] text-slate-400">real-build.jsx</span>
        </div>
        <div className="mt-2.5 space-y-1.5 font-mono text-xs">
          <p>
            <span className="text-[#F39924]">export function</span>{" "}
            <span className="text-white">CapstoneBuild</span>() &#123;
          </p>
          <p className="pl-3 text-slate-300">return &lt;IndustryWorkflow /&gt;;</p>
          <p>&#125;</p>
        </div>
      </div>
    );
  }

  if (stageIndex === 3) {
    return (
      <div className={`rounded-2xl border p-4 ${boxCls}`}>
        <div className="flex items-center gap-2 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
          <ClipboardCheck className="h-4 w-4" aria-hidden="true" />
          Skill Readiness Checklist
        </div>
        <ul className="mt-3 space-y-2 text-xs">
          {[
            "Core technical concepts verified",
            "Project implementation reviewed",
            "Readiness feedback documented",
          ].map((item) => (
            <li key={item} className="flex items-center gap-2 font-medium">
              <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
              <span>{item}</span>
            </li>
          ))}
        </ul>
      </div>
    );
  }

  if (stageIndex === 4) {
    return (
      <div className={`rounded-2xl border p-4 ${boxCls}`}>
        <div className="flex items-center gap-2 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
          <FileText className="h-4 w-4" aria-hidden="true" />
          Interview & Resume Preparation
        </div>
        <div className="mt-3 grid grid-cols-2 gap-2.5 text-xs">
          <div className={`rounded-xl border p-3 ${isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"}`}>
            <p className="font-bold">Resume Clarity</p>
            <p className={`mt-0.5 text-[11px] ${mutedCls}`}>Project-led storytelling</p>
          </div>
          <div className={`rounded-xl border p-3 ${isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"}`}>
            <p className="font-bold">Mock Interviews</p>
            <p className={`mt-0.5 text-[11px] ${mutedCls}`}>Structured problem solving</p>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className={`rounded-2xl border p-4 ${boxCls}`}>
      <div className="flex items-center gap-2 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
        <Award className="h-4 w-4" aria-hidden="true" />
        Portfolio & Placement Assistance
      </div>
      <div className="mt-3 flex items-center justify-between gap-3 rounded-xl border border-[#F39924]/40 bg-[#F39924]/10 px-3.5 py-2.5 text-xs font-semibold">
        <span>Documented Project Portfolio</span>
        <span className="rounded-full bg-[#F39924] px-2.5 py-0.5 font-mono text-[10px] font-bold text-[#071A2B]">
          Career Ready
        </span>
      </div>
    </div>
  );
}

export default function StudentJourney() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [activeIndex, setActiveIndex] = useState(0);
  const timelineRef = useRef(null);
  const itemRefs = useRef([]);
  const isProgrammaticScroll = useRef(false);

  const { scrollY, scrollYProgress } = useScroll({
    target: timelineRef,
    offset: ["start 70%", "end 45%"],
  });

  const railScale = useSpring(scrollYProgress, {
    stiffness: 160,
    damping: 26,
    restDelta: 0.001,
  });

  const syncStageFromViewport = useCallback(() => {
    if (isProgrammaticScroll.current) return;
    const elements = itemRefs.current;
    if (!elements.length) return;

    // Anchor below sticky navbar (~38% of viewport height)
    const anchorY = window.innerHeight * 0.38;
    let closestIndex = 0;
    let smallestDistance = Infinity;

    elements.forEach((el, idx) => {
      if (!el) return;
      const rect = el.getBoundingClientRect();
      const centerY = rect.top + rect.height / 2;
      const distance = Math.abs(centerY - anchorY);
      if (distance < smallestDistance) {
        smallestDistance = distance;
        closestIndex = idx;
      }
    });

    setActiveIndex((prev) => (prev === closestIndex ? prev : closestIndex));
  }, []);

  useMotionValueEvent(scrollY, "change", () => {
    syncStageFromViewport();
  });

  useEffect(() => {
    syncStageFromViewport();
  }, [syncStageFromViewport]);

  const handleSelectStage = (idx) => {
    setActiveIndex(idx);
    const target = itemRefs.current[idx];
    if (target) {
      isProgrammaticScroll.current = true;
      target.scrollIntoView({
        behavior: shouldReduceMotion ? "auto" : "smooth",
        block: "center",
      });
      window.setTimeout(() => {
        isProgrammaticScroll.current = false;
      }, 650);
    }
  };

  const activeStage = STAGES[activeIndex];
  const ActiveIcon = activeStage.icon;

  return (
    <section
      aria-labelledby="about-journey-heading"
      className={`border-t transition-colors duration-300 ${
        isDark
          ? "border-white/10 bg-[#0B2237] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 py-16 sm:px-6 sm:py-24 lg:px-8">
        <div className="grid gap-10 lg:grid-cols-12 lg:items-start lg:gap-12">
          {/* Left Sticky Editorial Column (sticky on lg+ only, natural stack on mobile/tablet) */}
          <div className="lg:sticky lg:top-28 lg:col-span-5">
            <p
              className={`font-mono text-xs font-semibold uppercase tracking-[0.2em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Student Journey
            </p>
            <h2
              id="about-journey-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl lg:text-[2.5rem] lg:leading-[1.12]"
            >
              Six clear milestones from{" "}
              <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>
                learning to placement.
              </span>
            </h2>
            <p
              className={`mt-3 text-sm leading-relaxed sm:text-base ${
                isDark ? "text-slate-300" : "text-[#475569]"
              }`}
            >
              Every stage builds directly on the previous one, so learners always know
              where they stand and what comes next.
            </p>

            {/* Dynamic Scroll-Synchronized Editorial Spotlight */}
            <div
              aria-live="polite"
              className={`mt-6 rounded-3xl border p-6 shadow-sm ${
                isDark
                  ? "border-white/10 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white"
              }`}
            >
              {/* Stage Indicator + Compact Progress Segments */}
              <div className="flex items-center justify-between gap-3">
                <span
                  className={`font-mono text-xs font-bold uppercase tracking-[0.16em] tabular-nums ${
                    isDark ? "text-[#F39924]" : "text-[#B6630F]"
                  }`}
                >
                  STAGE {activeStage.num} / 06
                </span>
                <div className="flex items-center gap-1" aria-hidden="true">
                  {STAGES.map((stage, i) => (
                    <span
                      key={stage.num}
                      className={`h-1.5 rounded-full transition-all duration-300 ${
                        i === activeIndex
                          ? "w-6 bg-[#F39924]"
                          : i < activeIndex
                          ? "w-2.5 bg-[#F39924]/55"
                          : isDark
                          ? "w-2 bg-white/15"
                          : "w-2 bg-[#E2E8F0]"
                      }`}
                    />
                  ))}
                </div>
              </div>

              <motion.div
                key={activeStage.num}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 6 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.18, ease: EASE }}
                className="mt-5 space-y-4"
              >
                  <div className="flex items-center gap-3.5">
                    <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-[#F39924] text-[#071A2B]">
                      <ActiveIcon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <h3 className="font-display text-2xl font-bold tracking-tight">
                      {activeStage.label}
                    </h3>
                  </div>

                  <p
                    className={`text-sm leading-relaxed sm:text-[15px] ${
                      isDark ? "text-slate-200" : "text-[#475569]"
                    }`}
                  >
                    {activeStage.detail}
                  </p>

                  <StageVisual
                    stageIndex={activeIndex}
                    isDark={isDark}
                    shouldReduceMotion={shouldReduceMotion}
                  />
                </motion.div>
            </div>
          </div>

          {/* Right Column: Scrolling Milestones + Progress Rail */}
          <div ref={timelineRef} className="relative lg:col-span-7">
            {/* Vertical Scroll Progress Rail */}
            <div
              aria-hidden="true"
              className={`absolute bottom-8 left-[23px] top-8 w-0.5 ${
                isDark ? "bg-white/10" : "bg-[#E2E8F0]"
              }`}
            >
              <motion.div
                style={{
                  scaleY: shouldReduceMotion ? 1 : railScale,
                  transformOrigin: "top center",
                }}
                className="h-full w-full bg-gradient-to-b from-[#F39924] via-[#F39924] to-[#B6630F]"
              />
            </div>

            <ol className="space-y-4 sm:space-y-5">
              {STAGES.map((stage, idx) => {
                const Icon = stage.icon;
                const isSelected = idx === activeIndex;
                const isCompleted = idx < activeIndex;

                return (
                  <li
                    key={stage.num}
                    ref={(el) => {
                      itemRefs.current[idx] = el;
                    }}
                    className="relative pl-16"
                  >
                    <button
                      type="button"
                      onClick={() => handleSelectStage(idx)}
                      aria-current={isSelected ? "step" : undefined}
                      className={`group flex min-h-[44px] w-full items-start justify-between gap-4 rounded-2xl border p-5 text-left transition-all duration-300 sm:p-6 ${
                        isSelected
                          ? isDark
                            ? "border-[#F39924]/70 bg-[#0F2E49] shadow-[0_14px_34px_rgba(0,0,0,0.28)]"
                            : "border-[#F39924] bg-white shadow-[0_12px_30px_rgba(15,23,42,0.06)]"
                          : isDark
                          ? "border-white/10 bg-[#071A2B]/80 hover:border-white/25"
                          : "border-[#E2E8F0] bg-white/85 hover:border-slate-300 hover:bg-white"
                      }`}
                    >
                      <span
                        className={`absolute left-0 top-5 flex h-12 w-12 items-center justify-center rounded-full border-2 transition-all duration-300 ${
                          isSelected
                            ? "border-[#F39924] bg-[#F39924] text-[#071A2B] shadow-[0_0_20px_rgba(243,153,36,0.35)]"
                            : isCompleted
                            ? "border-[#F39924] bg-[#071A2B] text-[#F39924]"
                            : isDark
                            ? "border-white/15 bg-[#071A2B] text-slate-300 group-hover:border-[#F39924]/50"
                            : "border-[#E2E8F0] bg-white text-[#133B5D] group-hover:border-[#F39924]"
                        }`}
                      >
                        {isCompleted ? (
                          <CheckCircle2 className="h-5 w-5" aria-hidden="true" />
                        ) : (
                          <Icon className="h-5 w-5" aria-hidden="true" />
                        )}
                      </span>

                      <div className="min-w-0">
                        <div className="flex items-center gap-2.5">
                          <span
                            className={`font-mono text-xs font-bold tracking-[0.14em] ${
                              isSelected
                                ? isDark
                                  ? "text-[#F39924]"
                                  : "text-[#B6630F]"
                                : isDark
                                ? "text-slate-400"
                                : "text-slate-500"
                            }`}
                          >
                            {stage.num}
                          </span>
                          <h3 className="font-display text-lg font-bold sm:text-xl">
                            {stage.label}
                          </h3>
                        </div>
                        <p
                          className={`mt-1.5 text-sm leading-relaxed ${
                            isDark ? "text-slate-300" : "text-[#475569]"
                          }`}
                        >
                          {stage.note}
                        </p>
                      </div>
                    </button>
                  </li>
                );
              })}
            </ol>
          </div>
        </div>
      </div>
    </section>
  );
}
