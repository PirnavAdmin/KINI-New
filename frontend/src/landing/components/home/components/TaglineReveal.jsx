import { useRef, useState } from "react";
import {
  AnimatePresence,
  motion,
  useMotionValueEvent,
  useReducedMotion,
  useScroll,
  useSpring,
} from "framer-motion";
import { CheckCircle2, Code2, MessageSquareCode, Sparkles } from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const STATEMENT_WORDS = [
  "Great",
  "engineers",
  "aren't",
  "built",
  "from",
  "passive",
  "videos.",
  "They",
  "grow",
  "through",
  "live",
  "mentorship,",
  "real",
  "code,",
  "and",
  "guided",
  "practice.",
];

const STORY_STATES = [
  {
    id: "mentorship",
    step: "01",
    label: "Live Mentorship",
    icon: MessageSquareCode,
    eyebrow: "Illustrative Preview · Cohort Session",
    title: "Real-time feedback from senior engineers",
    description:
      "Weekly architecture reviews, live debugging, and direct Q&A so blockers are solved in minutes—not days.",
    codeLines: [
      "// Mentor Note — Auth Middleware",
      "const verifySession = async (req, res, next) => {",
      "  const token = req.cookies?.access_token;",
      "  if (!token) return res.status(401).end();",
      "  return next();",
      "};",
    ],
    badge: "Live PR Review · Active Cohort",
  },
  {
    id: "code",
    step: "02",
    label: "Real Code",
    icon: Code2,
    eyebrow: "Illustrative Preview · Production Repo",
    title: "Ship portfolio-grade features every sprint",
    description:
      "Write clean, tested frontend and backend code using industry Git workflows instead of passive toy exercises.",
    codeLines: [
      "export async function submitSprint(repoUrl) {",
      "  const checks = await runTestSuite(repoUrl);",
      "  if (!checks.passed) throw new Error('Fix tests');",
      "  return { status: 'merged', ready: true };",
      "}",
    ],
    badge: "CI Checks Passing · 12/12",
  },
  {
    id: "practice",
    step: "03",
    label: "Guided Practice",
    icon: Sparkles,
    eyebrow: "Illustrative Preview · Milestone Track",
    title: "Structured drills that build interview readiness",
    description:
      "Progress from foundational logic to system design, mock interviews, and production deployment milestones.",
    codeLines: [
      "Milestone 01: Core Data & APIs       [Completed]",
      "Milestone 02: Full-Stack Integration [Completed]",
      "Milestone 03: Live Mock Interview    [In Review]",
    ],
    badge: "Guided Path · Step-by-Step",
  },
];

const EASE = [0.22, 1, 0.36, 1];

export default function TaglineReveal() {
  const { isDark } = useThemeContext();
  const sectionRef = useRef(null);
  const shouldReduceMotion = useReducedMotion();
  const [revealedCount, setRevealedCount] = useState(
    shouldReduceMotion ? STATEMENT_WORDS.length : 6,
  );
  const [manualStageIndex, setManualStageIndex] = useState(null);
  const [scrollStageIndex, setScrollStageIndex] = useState(0);

  const { scrollYProgress } = useScroll({
    target: sectionRef,
    offset: ["start 0.85", "end 0.45"],
  });
  const smoothProgress = useSpring(scrollYProgress, {
    stiffness: 180,
    damping: 28,
    restDelta: 0.001,
  });

  useMotionValueEvent(smoothProgress, "change", (latest) => {
    if (shouldReduceMotion) return;
    const clamped = Math.min(1, Math.max(0, latest));
    const nextWords = Math.max(6, Math.round(clamped * STATEMENT_WORDS.length));
    setRevealedCount(nextWords);

    if (clamped < 0.38) setScrollStageIndex(0);
    else if (clamped < 0.72) setScrollStageIndex(1);
    else setScrollStageIndex(2);
  });

  const activeStageIndex =
    manualStageIndex !== null ? manualStageIndex : scrollStageIndex;
  const activeStage = STORY_STATES[activeStageIndex] || STORY_STATES[0];
  const ActiveIcon = activeStage.icon;

  return (
    <section
      ref={sectionRef}
      aria-label="KINI philosophy"
      className={`border-y py-16 transition-colors sm:py-24 ${
        isDark
          ? "border-white/10 bg-[#071A2B] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto grid max-w-[1400px] grid-cols-1 items-center gap-10 px-4 sm:px-6 lg:grid-cols-12 lg:gap-12 lg:px-8">
        {/* LEFT (7 cols): Scroll-Scrubbed Editorial Statement + Stage Selector */}
        <div className="lg:col-span-7">
          <p
            className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            The KINI Learning Model
          </p>

          <p
            className="mt-4 max-w-[740px] font-display text-3xl font-semibold leading-[1.2] tracking-[-0.02em] sm:text-4xl lg:text-[2.75rem]"
            style={{ textWrap: "balance" }}
          >
            {STATEMENT_WORDS.map((word, index) => {
              const isRevealed = shouldReduceMotion || index < revealedCount;
              const isAccent =
                word === "live" ||
                word === "mentorship," ||
                word === "real" ||
                word === "code,";

              const revealedColor = isAccent
                ? isDark
                  ? "#F39924"
                  : "#B6630F"
                : isDark
                  ? "#FFFFFF"
                  : "#0F172A";

              const unrevealedColor = isDark ? "#94A3B8" : "#64748B";

              return (
                <span
                  key={`${word}-${index}`}
                  className="inline-block transition-all duration-300"
                  style={{
                    opacity: isRevealed ? 1 : 0.45,
                    color: isRevealed ? revealedColor : unrevealedColor,
                    transitionTimingFunction: "cubic-bezier(0.22, 1, 0.36, 1)",
                  }}
                >
                  {word}
                  {index < STATEMENT_WORDS.length - 1 ? "\u00A0" : ""}
                </span>
              );
            })}
          </p>

          {/* Interactive 3-State Sync Pills */}
          <div
            className="mt-8 flex flex-wrap gap-2.5"
            role="tablist"
            aria-label="KINI learning pillars"
          >
            {STORY_STATES.map((stage, idx) => {
              const Icon = stage.icon;
              const isSelected = idx === activeStageIndex;
              return (
                <button
                  key={stage.id}
                  type="button"
                  role="tab"
                  aria-selected={isSelected}
                  onClick={() => setManualStageIndex(idx)}
                  className={`inline-flex min-h-[44px] items-center gap-2 rounded-full border px-4 py-2 text-xs font-semibold transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:text-sm ${
                    isSelected
                      ? "border-[#F39924] bg-[#F39924] text-[#071A2B] shadow-sm"
                      : isDark
                        ? "border-white/15 bg-white/[0.04] text-slate-200 hover:border-white/30 hover:bg-white/10"
                        : "border-[#E2E8F0] bg-white text-[#133B5D] hover:border-[#133B5D]/40"
                  }`}
                >
                  <Icon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
                  <span>
                    {stage.step} &middot; {stage.label}
                  </span>
                </button>
              );
            })}
          </div>
        </div>

        {/* RIGHT (5 cols): Animated Illustrative Storytelling Card */}
        <div className="lg:col-span-5">
          <div className="overflow-hidden rounded-2xl border border-white/12 bg-[#0F2E49] p-5 text-white shadow-xl sm:p-6">
            <AnimatePresence mode="wait">
              <motion.div
                key={activeStage.id}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                exit={shouldReduceMotion ? undefined : { opacity: 0, y: -8 }}
                transition={{ duration: 0.25, ease: EASE }}
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="inline-flex items-center gap-2 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
                    <ActiveIcon className="h-3.5 w-3.5" aria-hidden="true" />
                    <span>{activeStage.eyebrow}</span>
                  </span>
                  <span className="font-mono text-xs text-slate-400">
                    {activeStage.step} / 03
                  </span>
                </div>

                <h3 className="mt-3 font-display text-lg font-semibold text-white sm:text-xl">
                  {activeStage.title}
                </h3>
                <p className="mt-1.5 text-xs leading-relaxed text-slate-300 sm:text-sm">
                  {activeStage.description}
                </p>

                {/* Lightweight Code / Milestone Panel */}
                <div className="mt-4 overflow-hidden rounded-xl border border-white/10 bg-[#071A2B] p-4 font-mono text-[11px] leading-relaxed text-slate-200 sm:text-xs">
                  <div className="mb-2.5 flex items-center gap-1.5" aria-hidden="true">
                    <span className="h-2.5 w-2.5 rounded-full bg-rose-400/80" />
                    <span className="h-2.5 w-2.5 rounded-full bg-[#F39924]/90" />
                    <span className="h-2.5 w-2.5 rounded-full bg-emerald-400/80" />
                  </div>
                  <pre className="overflow-x-auto whitespace-pre-wrap break-words text-slate-200">
                    {activeStage.codeLines.join("\n")}
                  </pre>
                </div>

                <div className="mt-4 flex items-center justify-between gap-2 border-t border-white/10 pt-3">
                  <span className="inline-flex items-center gap-1.5 text-xs font-medium text-emerald-300">
                    <CheckCircle2 className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />
                    <span>{activeStage.badge}</span>
                  </span>
                  <div className="flex gap-1" aria-hidden="true">
                    {STORY_STATES.map((s, idx) => (
                      <span
                        key={s.id}
                        className={`h-1.5 rounded-full transition-all duration-300 ${
                          idx === activeStageIndex
                            ? "w-6 bg-[#F39924]"
                            : "w-2 bg-white/20"
                        }`}
                      />
                    ))}
                  </div>
                </div>
              </motion.div>
            </AnimatePresence>
          </div>
        </div>
      </div>
    </section>
  );
}
