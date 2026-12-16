import { useRef, useState } from "react";
import { motion, useReducedMotion } from "framer-motion";
import {
  Radio,
  Code2,
  BriefcaseBusiness,
  UsersRound,
  Sparkles,
  Server,
  Brain,
  Check,
  Award,
} from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const TRACK_DETAILS = {
  frontend: {
    label: "Frontend",
    icon: Code2,
    summary: "Build responsive, modern interfaces with React, Next.js, TypeScript, and clean state management.",
    items: ["React & Next.js", "TypeScript Mastery", "Responsive Design", "API Integration"],
  },
  backend: {
    label: "Backend",
    icon: Server,
    summary: "Design scalable APIs, manage databases, and deploy cloud-native server applications.",
    items: ["Node.js & Express", "REST & GraphQL APIs", "Database Design", "Cloud Deployment"],
  },
  ai: {
    label: "AI & ML",
    icon: Brain,
    summary: "Master machine learning, deep learning, and build intelligent applications that solve real problems.",
    items: ["Python & ML", "Neural Networks", "NLP & Computer Vision", "AI Deployment"],
  },
};

const EASE = [0.22, 1, 0.36, 1];

export default function EcosystemBento() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [activeTrack, setActiveTrack] = useState("frontend");
  const tabRefs = useRef([]);
  const trackKeys = Object.keys(TRACK_DETAILS);
  const track = TRACK_DETAILS[activeTrack];

  const handleTabKeyDown = (e, index) => {
    let nextIndex = null;
    if (e.key === "ArrowRight") nextIndex = (index + 1) % trackKeys.length;
    else if (e.key === "ArrowLeft") nextIndex = (index - 1 + trackKeys.length) % trackKeys.length;
    else if (e.key === "Home") nextIndex = 0;
    else if (e.key === "End") nextIndex = trackKeys.length - 1;

    if (nextIndex !== null) {
      e.preventDefault();
      setActiveTrack(trackKeys[nextIndex]);
      tabRefs.current[nextIndex]?.focus();
    }
  };

  const cardBase = isDark
    ? "border-white/10 bg-[#0F2E49] text-white"
    : "border-[#E2E8F0] bg-white text-[#0F172A]";

  const mutedText = isDark ? "text-slate-300" : "text-[#475569]";

  return (
    <section
      aria-labelledby="ecosystem-heading"
      className={`py-16 sm:py-20 transition-colors ${
        isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="max-w-2xl">
          <p
            className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            The KINI Learning Ecosystem
          </p>
          <h2
            id="ecosystem-heading"
            className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
            style={{ textWrap: "balance" }}
          >
            Built for practical mastery,{" "}
            <span className={isDark ? "text-[#F39924]" : "text-[#133B5D]"}>
              structured for real careers.
            </span>
          </h2>
          <p className={`mt-3 text-base leading-relaxed ${mutedText}`}>
            Live mentor-led cohorts, hands-on engineering tracks, internship experience, and dedicated career preparation in one unified platform.
          </p>
        </div>

        {/* Asymmetric 12-Column Bento Grid */}
        <motion.div
          initial={shouldReduceMotion ? false : { opacity: 0, y: 18 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.12 }}
          transition={{ duration: 0.5, ease: EASE }}
          className="mt-10 grid grid-cols-1 gap-5 lg:grid-cols-12"
        >
          {/* Tile 1 (7 cols): Live Training + Interactive Career Tracks */}
          <div className={`rounded-2xl border p-6 sm:p-8 lg:col-span-7 ${cardBase}`}>
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div className="inline-flex items-center gap-2.5">
                <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F39924]/15 text-[#F39924]">
                  <Radio className="h-5 w-5" aria-hidden="true" />
                </span>
                <div>
                  <h3 className="font-display text-lg font-semibold">100% Live Mentor-Led Training</h3>
                  <p className={`text-xs ${mutedText}`}>Interactive sessions with real-time Q&amp;A</p>
                </div>
              </div>

              {/* Track Switcher */}
              <div
                className={`inline-flex rounded-full border p-1 ${
                  isDark ? "border-white/10 bg-[#071A2B]" : "border-[#E2E8F0] bg-[#FAF9F6]"
                }`}
                role="tablist"
                aria-label="Core engineering tracks"
              >
                {Object.entries(TRACK_DETAILS).map(([key, item], index) => {
                  const active = key === activeTrack;
                  return (
                    <button
                      key={key}
                      ref={(el) => {
                        tabRefs.current[index] = el;
                      }}
                      id={`bento-track-tab-${key}`}
                      type="button"
                      role="tab"
                      aria-selected={active}
                      aria-controls="bento-track-panel"
                      tabIndex={active ? 0 : -1}
                      onClick={() => setActiveTrack(key)}
                      onKeyDown={(e) => handleTabKeyDown(e, index)}
                      className={`relative rounded-full px-3.5 py-1.5 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        active
                          ? "text-white"
                          : isDark
                            ? "text-slate-300 hover:text-white"
                            : "text-[#475569] hover:text-[#0F172A]"
                      }`}
                    >
                      {active && (
                        <motion.span
                          layoutId={shouldReduceMotion ? undefined : "bento-track-pill"}
                          transition={{ type: "spring", stiffness: 420, damping: 32 }}
                          className="absolute inset-0 rounded-full bg-[#133B5D]"
                          aria-hidden="true"
                        />
                      )}
                      <span className="relative z-10">{item.label}</span>
                    </button>
                  );
                })}
              </div>
            </div>

            <div
              id="bento-track-panel"
              role="tabpanel"
              aria-labelledby={`bento-track-tab-${activeTrack}`}
              className={`mt-6 rounded-xl border p-5 ${
                isDark ? "border-white/10 bg-[#071A2B]/60" : "border-[#E2E8F0] bg-[#FAF9F6]"
              }`}
            >
              <div className="flex items-center gap-2">
                <track.icon className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                <span className="font-display text-sm font-semibold">{track.label} Engineering Track</span>
              </div>
              <p className={`mt-2 text-sm leading-relaxed ${mutedText}`}>{track.summary}</p>
              <ul className="mt-4 grid grid-cols-1 gap-2 sm:grid-cols-2">
                {track.items.map((skill) => (
                  <li key={skill} className="flex items-center gap-2 text-xs font-medium">
                    <Check className="h-3.5 w-3.5 shrink-0 text-[#F39924]" aria-hidden="true" />
                    <span>{skill}</span>
                  </li>
                ))}
              </ul>

              {/* Magic UI-inspired Animated Beam pipeline connecting learning stages */}
              <div
                className={`mt-5 border-t pt-4 ${isDark ? "border-white/10" : "border-[#E2E8F0]"}`}
                aria-label="Core learning progression"
              >
                <div className="relative flex items-center justify-between gap-2 text-[11px] font-mono">
                  <span className={`z-10 rounded-full border px-2.5 py-1 font-medium ${isDark ? "border-white/15 bg-[#0F2E49] text-slate-200" : "border-[#E2E8F0] bg-white text-[#133B5D]"}`}>
                    1. Live Cohort
                  </span>
                  <div className="relative h-4 flex-1 overflow-hidden" aria-hidden="true">
                    <svg className="h-full w-full" viewBox="0 0 120 16" preserveAspectRatio="none">
                      <line x1="0" y1="8" x2="120" y2="8" stroke={isDark ? "rgba(255,255,255,0.16)" : "#CBD5E1"} strokeWidth="1.5" strokeDasharray="3 3" />
                      {!shouldReduceMotion && (
                        <motion.circle
                          r="3"
                          cy="8"
                          fill="#F39924"
                          initial={{ cx: 4 }}
                          animate={{ cx: [4, 116] }}
                          transition={{ duration: 2.2, repeat: Infinity, ease: "linear" }}
                        />
                      )}
                    </svg>
                  </div>
                  <span className={`z-10 rounded-full border px-2.5 py-1 font-medium ${isDark ? "border-white/15 bg-[#0F2E49] text-slate-200" : "border-[#E2E8F0] bg-white text-[#133B5D]"}`}>
                    2. Real Projects
                  </span>
                  <div className="relative hidden h-4 flex-1 overflow-hidden sm:block" aria-hidden="true">
                    <svg className="h-full w-full" viewBox="0 0 120 16" preserveAspectRatio="none">
                      <line x1="0" y1="8" x2="120" y2="8" stroke={isDark ? "rgba(255,255,255,0.16)" : "#CBD5E1"} strokeWidth="1.5" strokeDasharray="3 3" />
                      {!shouldReduceMotion && (
                        <motion.circle
                          r="3"
                          cy="8"
                          fill="#F39924"
                          initial={{ cx: 4 }}
                          animate={{ cx: [4, 116] }}
                          transition={{ duration: 2.2, delay: 1.1, repeat: Infinity, ease: "linear" }}
                        />
                      )}
                    </svg>
                  </div>
                  <span className="z-10 hidden rounded-full border border-[#F39924]/40 bg-[#F39924]/15 px-2.5 py-1 font-medium text-[#F39924] sm:inline-block">
                    3. Career Ready
                  </span>
                </div>
              </div>
            </div>
          </div>

          {/* Tile 2 (5 cols): Deep Navy Contrast — Internships & Placement Assistance */}
          <div className="flex flex-col justify-between rounded-2xl border border-white/10 bg-[#133B5D] p-6 text-white sm:p-8 lg:col-span-5">
            <div>
              <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F39924] text-[#071A2B]">
                <BriefcaseBusiness className="h-5 w-5" aria-hidden="true" />
              </span>
              <h3 className="mt-5 font-display text-xl font-semibold">
                Structured Internships &amp; Placement Support
              </h3>
              <p className="mt-2.5 text-sm leading-relaxed text-slate-200">
                Apply your skills in real team workflows, followed by resume guidance, LinkedIn optimization, mock interviews, and dedicated career assistance.
              </p>
            </div>

            <div className="mt-6 flex flex-wrap gap-2 border-t border-white/15 pt-4">
              <span className="rounded-full bg-white/10 px-3 py-1 font-mono text-[11px] text-white">
                Resume &amp; Portfolio Review
              </span>
              <span className="rounded-full bg-white/10 px-3 py-1 font-mono text-[11px] text-white">
                Mock Interviews
              </span>
            </div>
          </div>

          {/* Tile 3 (4 cols): Real-World Projects */}
          <div className={`rounded-2xl border p-6 transition-colors ${cardBase} lg:col-span-4`}>
            <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#133B5D]/10 text-[#133B5D] dark:bg-white/10 dark:text-[#F39924]">
              <Code2 className="h-5 w-5" aria-hidden="true" />
            </span>
            <h3 className="mt-4 font-display text-base font-semibold">Real-World Projects</h3>
            <p className={`mt-2 text-sm leading-relaxed ${mutedText}`}>
              Build practical, portfolio-ready applications that demonstrate production problem-solving to hiring teams.
            </p>
          </div>

          {/* Tile 4 (4 cols): Focused Cohorts & Mentorship */}
          <div className={`rounded-2xl border p-6 transition-colors ${cardBase} lg:col-span-4`}>
            <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#133B5D]/10 text-[#133B5D] dark:bg-white/10 dark:text-[#F39924]">
              <UsersRound className="h-5 w-5" aria-hidden="true" />
            </span>
            <h3 className="mt-4 font-display text-base font-semibold">Focused Cohort Sizes</h3>
            <p className={`mt-2 text-sm leading-relaxed ${mutedText}`}>
              Learn in smaller batches with industry-experienced mentors for direct feedback and personalized guidance.
            </p>
          </div>

          {/* Tile 5 (4 cols): AI Mentorship & Credentials */}
          <div className={`rounded-2xl border p-6 transition-colors ${cardBase} lg:col-span-4`}>
            <div className="flex items-center gap-2">
              <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F39924]/15 text-[#B6630F] dark:text-[#F39924]">
                <Sparkles className="h-5 w-5" aria-hidden="true" />
              </span>
              <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#133B5D]/10 text-[#133B5D] dark:bg-white/10 dark:text-white">
                <Award className="h-5 w-5" aria-hidden="true" />
              </span>
            </div>
            <h3 className="mt-4 font-display text-base font-semibold">AI Guidance &amp; Credentials</h3>
            <p className={`mt-2 text-sm leading-relaxed ${mutedText}`}>
              Pair Kini Assistant study support with recognized program credentials that validate your completed work.
            </p>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
