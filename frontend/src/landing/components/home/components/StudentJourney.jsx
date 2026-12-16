import { useEffect, useRef, useState } from "react";
import {
  AnimatePresence,
  motion,
  useInView,
  useReducedMotion,
  useScroll,
  useSpring,
} from "framer-motion";
import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  Briefcase,
  ClipboardCheck,
  Code2,
  Handshake,
  Sparkles,
  Trophy,
} from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { learningProcessSteps } from "../data/homeData";

function renderStepIcon(title = "", className = "h-4 w-4") {
  const t = title.toLowerCase();
  if (t.includes("enroll") || t.includes("onboard")) return <ClipboardCheck className={className} aria-hidden="true" />;
  if (t.includes("learn")) return <BookOpen className={className} aria-hidden="true" />;
  if (t.includes("project") || t.includes("build")) return <Code2 className={className} aria-hidden="true" />;
  if (t.includes("intern")) return <Handshake className={className} aria-hidden="true" />;
  if (t.includes("career") || t.includes("prep") || t.includes("interview")) return <Briefcase className={className} aria-hidden="true" />;
  if (t.includes("hire") || t.includes("offer") || t.includes("placement")) return <Trophy className={className} aria-hidden="true" />;
  return <Sparkles className={className} aria-hidden="true" />;
}

const INTERNSHIP_DURATION_WEEKS = 4;

function shiftWeeksBy(durationStr = "", weeksToAdd) {
  const match = durationStr.match(/^Weeks\s+(\d+)[–-](\d+)$/i);
  if (!match) return durationStr;
  const start = Number(match[1]) + weeksToAdd;
  const end = Number(match[2]) + weeksToAdd;
  return `Weeks ${start}–${end}`;
}

function withInternship(steps) {
  if (steps.some((s) => /intern/i.test(s.title))) return steps;

  const insertIndex = steps.findIndex((s) => /career|prep|interview/i.test(s.title));
  const idx = insertIndex === -1 ? Math.max(steps.length - 1, 0) : insertIndex;

  const before = steps.slice(0, idx);
  const after = steps.slice(idx).map((s) => ({
    ...s,
    duration: shiftWeeksBy(s.duration, INTERNSHIP_DURATION_WEEKS),
  }));

  const internshipStep = {
    title: "Internship",
    desc: "Apply everything you've learned in a structured internship — real tickets, stand-ups, and mentor feedback before you interview for placement.",
    duration: "Weeks 17–20",
  };

  return [...before, internshipStep, ...after].map((s, i) => ({ ...s, step: i + 1 }));
}

function JourneyMilestoneItem({ step, isActive, isDark, onSelect, onAutoVisible }) {
  const itemRef = useRef(null);
  const inView = useInView(itemRef, { margin: "-42% 0px -42% 0px" });

  useEffect(() => {
    if (inView) onAutoVisible(step.step);
  }, [inView, step.step, onAutoVisible]);

  return (
    <li ref={itemRef} className="relative pl-8 sm:pl-10">
      {/* Timeline node */}
      <span
        aria-hidden="true"
        className={`absolute left-0 top-5 flex h-6 w-6 items-center justify-center rounded-full border-2 text-[11px] font-mono font-bold transition-colors ${
          isActive
            ? "border-[#F39924] bg-[#F39924] text-[#071A2B]"
            : isDark
              ? "border-white/25 bg-[#071A2B] text-slate-300"
              : "border-[#CBD5E1] bg-white text-[#133B5D]"
        }`}
      >
        {step.step}
      </span>

      <button
        type="button"
        onClick={() => onSelect(step.step)}
        aria-pressed={isActive}
        className={`flex w-full flex-col rounded-2xl border p-5 text-left transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
          isActive
            ? isDark
              ? "border-[#F39924] bg-[#0F2E49] shadow-lg"
              : "border-[#133B5D] bg-[#FAF9F6] shadow-sm"
            : isDark
              ? "border-white/10 bg-[#0F2E49]/45 hover:border-white/25"
              : "border-[#E2E8F0] bg-white hover:border-[#133B5D]/35"
        }`}
      >
        <div className="flex w-full items-center justify-between gap-2">
          <div className="flex items-center gap-2.5">
            <span
              className={`flex h-9 w-9 items-center justify-center rounded-xl transition-colors ${
                isActive
                  ? "bg-[#F39924] text-[#071A2B]"
                  : isDark
                    ? "bg-white/10 text-[#F39924]"
                    : "bg-[#133B5D]/10 text-[#133B5D]"
              }`}
            >
              {renderStepIcon(step.title, "h-4 w-4")}
            </span>
            <h3 className="font-display text-base font-semibold sm:text-lg">{step.title}</h3>
          </div>
          <span
            className={`rounded-full px-3 py-1 font-mono text-[11px] font-semibold ${
              isDark ? "bg-white/10 text-slate-200" : "bg-slate-100 text-[#133B5D]"
            }`}
          >
            {step.duration}
          </span>
        </div>

        <p className={`mt-2.5 text-sm leading-relaxed ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
          {step.desc}
        </p>
      </button>
    </li>
  );
}

export default function StudentJourney() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const steps = withInternship(learningProcessSteps);
  const [activeStep, setActiveStep] = useState(steps[0]?.step || 1);
  const [manualLock, setManualLock] = useState(false);
  const listRef = useRef(null);

  const { scrollYProgress } = useScroll({
    target: listRef,
    offset: ["start 0.7", "end 0.5"],
  });
  const railScaleY = useSpring(scrollYProgress, {
    stiffness: 180,
    damping: 26,
    restDelta: 0.001,
  });

  const handleSelect = (stepNum) => {
    setManualLock(true);
    setActiveStep(stepNum);
  };

  const handleAutoVisible = (stepNum) => {
    if (!manualLock && !shouldReduceMotion) {
      setActiveStep(stepNum);
    }
  };

  const activeData = steps.find((s) => s.step === activeStep) || steps[0];
  const activeIdx = steps.findIndex((s) => s.step === activeData.step);

  return (
    <section
      aria-labelledby="journey-heading"
      className={`py-16 transition-colors sm:py-24 ${
        isDark ? "bg-[#071A2B] text-white" : "bg-white text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="max-w-2xl">
          <p
            className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            Student Learning Journey
          </p>
          <h2
            id="journey-heading"
            className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
            style={{ textWrap: "balance" }}
          >
            From Day 1 to Your{" "}
            <span className={isDark ? "text-[#F39924]" : "text-[#133B5D]"}>Next Role</span>
          </h2>
          <p className={`mt-2.5 text-base ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
            A structured progression combining live instruction, project deployment, internship practice, and career preparation.
          </p>
        </div>

        <div className="mt-10 grid grid-cols-1 items-start gap-8 lg:grid-cols-12 lg:gap-12">
          {/* LEFT (7 cols): Scroll-linked Milestones with Animated Progress Rail */}
          <div ref={listRef} className="relative lg:col-span-7">
            <div
              aria-hidden="true"
              className={`absolute bottom-6 left-[11px] top-6 w-[2px] ${
                isDark ? "bg-white/10" : "bg-[#E2E8F0]"
              }`}
            >
              {!shouldReduceMotion && (
                <motion.div
                  style={{ scaleY: railScaleY }}
                  className="h-full w-full origin-top bg-[#F39924]"
                />
              )}
            </div>

            <ol className="space-y-4">
              {steps.map((step) => (
                <JourneyMilestoneItem
                  key={step.step}
                  step={step}
                  isActive={activeStep === step.step}
                  isDark={isDark}
                  onSelect={handleSelect}
                  onAutoVisible={handleAutoVisible}
                />
              ))}
            </ol>
          </div>

          {/* RIGHT (5 cols): Desktop Sticky Visual Storytelling Card */}
          <div className="lg:sticky lg:top-28 lg:col-span-5">
            <div className="overflow-hidden rounded-2xl border border-white/12 bg-[#0F2E49] p-6 text-white shadow-xl sm:p-7">
              <AnimatePresence mode="wait">
                <motion.div
                  key={activeData.step}
                  initial={shouldReduceMotion ? false : { opacity: 0, y: 10 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={shouldReduceMotion ? undefined : { opacity: 0, y: -8 }}
                  transition={{ duration: 0.24, ease: [0.22, 1, 0.36, 1] }}
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-mono text-xs font-medium uppercase tracking-[0.16em] text-[#F39924]">
                      Stage {activeData.step} of {steps.length}
                    </span>
                    <span className="rounded-full bg-white/10 px-3 py-1 font-mono text-[11px] text-slate-200">
                      {activeData.duration}
                    </span>
                  </div>

                  <div className="mt-5 flex items-center gap-3.5">
                    <span className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-[#F39924] text-[#071A2B]">
                      {renderStepIcon(activeData.title, "h-6 w-6")}
                    </span>
                    <h3 className="font-display text-2xl font-bold text-white">
                      {activeData.title}
                    </h3>
                  </div>

                  <p className="mt-4 text-sm leading-relaxed text-slate-200">
                    {activeData.desc}
                  </p>

                  {/* Visual stage progress bar */}
                  <div className="mt-6 rounded-xl border border-white/10 bg-[#071A2B] p-4">
                    <div className="flex items-center justify-between font-mono text-[11px] text-slate-300">
                      <span>Journey Progress</span>
                      <span className="text-[#F39924]">
                        {Math.round(((activeIdx + 1) / steps.length) * 100)}%
                      </span>
                    </div>
                    <div className="mt-2 h-2 w-full overflow-hidden rounded-full bg-white/10">
                      <div
                        className="h-full rounded-full bg-[#F39924] transition-all duration-300"
                        style={{ width: `${((activeIdx + 1) / steps.length) * 100}%` }}
                      />
                    </div>
                  </div>
                </motion.div>
              </AnimatePresence>

              {/* Manual Prev/Next Milestone Controls */}
              <div className="mt-6 flex items-center justify-between border-t border-white/10 pt-4">
                <span className="font-mono text-[11px] text-slate-400">
                  {manualLock ? "Manual selection active" : "Scroll or click any step"}
                </span>
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    aria-label="Previous milestone"
                    disabled={activeIdx <= 0}
                    onClick={() => handleSelect(steps[Math.max(0, activeIdx - 1)].step)}
                    className="flex h-9 w-9 items-center justify-center rounded-full border border-white/15 bg-white/[0.06] text-white transition-colors hover:bg-white/15 disabled:opacity-35"
                  >
                    <ArrowLeft className="h-4 w-4" aria-hidden="true" />
                  </button>
                  <button
                    type="button"
                    aria-label="Next milestone"
                    disabled={activeIdx >= steps.length - 1}
                    onClick={() =>
                      handleSelect(steps[Math.min(steps.length - 1, activeIdx + 1)].step)
                    }
                    className="flex h-9 w-9 items-center justify-center rounded-full border border-white/15 bg-white/[0.06] text-white transition-colors hover:bg-white/15 disabled:opacity-35"
                  >
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
