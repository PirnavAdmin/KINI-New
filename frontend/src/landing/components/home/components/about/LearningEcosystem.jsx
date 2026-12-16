import { useState } from "react";
import { Link } from "react-router-dom";
import { motion, useReducedMotion } from "framer-motion";
import { ArrowRight, Building2, Check, Laptop } from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const TRACKS = [
  {
    id: "online",
    badge: "Mode 01 · Interactive Live",
    title: "Online Programs",
    subtitle: "Structured cohorts built for flexibility without losing live mentorship.",
    icon: Laptop,
    ctaLink: "/upskill-program",
    ctaLabel: "Explore Online Programs",
    highlights: [
      "Live Mentorship",
      "Project Based Learning",
      "Flexible Access",
      "Career Support",
    ],
    metricLabel: "Cohort Format",
    metricValue: "Live + Guided",
  },
  {
    id: "offline",
    badge: "Mode 02 · In-Person Immersion",
    title: "Offline Training",
    subtitle: "Classroom immersion with practical labs and direct trainer collaboration.",
    icon: Building2,
    ctaLink: "/upskill-program",
    ctaLabel: "Explore Offline Training",
    highlights: [
      "Expert Trainers",
      "Interactive Sessions",
      "Practical Labs",
      "Placement Support",
    ],
    metricLabel: "Campus Format",
    metricValue: "Labs + Mentors",
  },
];

const EASE = [0.22, 1, 0.36, 1];

export default function LearningEcosystem() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [focusedTrack, setFocusedTrack] = useState("online");

  return (
    <section
      aria-labelledby="about-ecosystem-heading"
      className={`border-t transition-colors duration-300 ${
        isDark
          ? "border-white/10 bg-[#0B2237] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 py-16 sm:px-6 sm:py-24 lg:px-8">
        {/* Header + Interactive Mode Switcher */}
        <div className="flex flex-col gap-6 lg:flex-row lg:items-end lg:justify-between">
          <div className="max-w-2xl">
            <p
              className={`font-mono text-xs font-semibold uppercase tracking-[0.2em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Learning Ecosystem
            </p>
            <h2
              id="about-ecosystem-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl lg:text-[2.65rem] lg:leading-[1.12]"
            >
              Two modes.{" "}
              <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>
                One consistent standard.
              </span>
            </h2>
            <p
              className={`mt-3 text-base leading-relaxed ${
                isDark ? "text-slate-300" : "text-[#475569]"
              }`}
            >
              Choose the format that fits your schedule without compromising mentorship,
              practical rigor or career support.
            </p>
          </div>

          {/* Quick Focus Switcher */}
          <div
            className={`inline-flex w-full rounded-xl border p-1 sm:w-auto ${
              isDark ? "border-white/10 bg-[#071A2B]" : "border-[#E2E8F0] bg-white"
            }`}
            role="group"
            aria-label="Highlight learning mode"
          >
            {TRACKS.map((track) => {
              const active = focusedTrack === track.id;
              return (
                <button
                  key={track.id}
                  type="button"
                  onClick={() => setFocusedTrack(track.id)}
                  aria-pressed={active}
                  className={`min-h-[44px] flex-1 rounded-lg px-4 py-2 text-xs font-semibold transition-all sm:flex-initial sm:text-sm ${
                    active
                      ? "bg-[#F39924] text-[#071A2B] shadow-sm"
                      : isDark
                      ? "text-slate-300 hover:text-white"
                      : "text-[#475569] hover:text-[#0F172A]"
                  }`}
                >
                  {track.title}
                </button>
              );
            })}
          </div>
        </div>

        {/* Distinct Split Panels */}
        <div className="mt-10 grid gap-6 lg:grid-cols-2 lg:gap-8">
          {TRACKS.map((track, idx) => {
            const Icon = track.icon;
            const isOnline = track.id === "online";
            const isFocused = focusedTrack === track.id;

            return (
              <motion.article
                key={track.id}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 18 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, amount: 0.2 }}
                transition={{
                  duration: 0.5,
                  delay: shouldReduceMotion ? 0 : idx * 0.1,
                  ease: EASE,
                }}
                onMouseEnter={() => setFocusedTrack(track.id)}
                className={`relative flex flex-col justify-between overflow-hidden rounded-3xl border p-6 transition-all duration-300 sm:p-9 ${
                  isOnline
                    ? "border-[#133B5D] bg-[#071A2B] text-white"
                    : isDark
                    ? "border-white/15 bg-[#0F2E49] text-white"
                    : "border-[#E2E8F0] bg-white text-[#0F172A]"
                } ${
                  isFocused
                    ? "ring-2 ring-[#F39924]/70 shadow-[0_20px_50px_rgba(7,26,43,0.18)]"
                    : "shadow-sm"
                }`}
              >
                {/* Mode-specific subtle visual header */}
                <div>
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <span
                      className={`inline-flex items-center gap-2 rounded-full border px-3 py-1 font-mono text-[11px] font-semibold uppercase tracking-[0.14em] ${
                        isOnline || isDark
                          ? "border-[#F39924]/30 bg-[#F39924]/10 text-[#F39924]"
                          : "border-[#F39924]/40 bg-[#F39924]/10 text-[#B6630F]"
                      }`}
                    >
                      {isOnline && (
                        <span
                          className={`h-2 w-2 rounded-full bg-[#F39924] ${
                            shouldReduceMotion ? "" : "animate-pulse"
                          }`}
                          aria-hidden="true"
                        />
                      )}
                      {track.badge}
                    </span>

                    <span
                      className={`font-mono text-xs ${
                        isOnline || isDark ? "text-slate-300" : "text-[#475569]"
                      }`}
                    >
                      {track.metricValue}
                    </span>
                  </div>

                  <div className="mt-6 flex items-start gap-4">
                    <span
                      className={`flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl ${
                        isOnline
                          ? "bg-[#F39924] text-[#071A2B]"
                          : isDark
                          ? "bg-[#133B5D] text-[#F39924]"
                          : "bg-[#071A2B] text-[#F39924]"
                      }`}
                    >
                      <Icon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <div>
                      <h3 className="font-display text-2xl font-bold tracking-tight sm:text-[1.7rem]">
                        {track.title}
                      </h3>
                      <p
                        className={`mt-2 text-sm leading-relaxed sm:text-base ${
                          isOnline || isDark ? "text-slate-300" : "text-[#475569]"
                        }`}
                      >
                        {track.subtitle}
                      </p>
                    </div>
                  </div>

                  {/* Divider */}
                  <div
                    className={`my-7 h-px w-full ${
                      isOnline || isDark ? "bg-white/10" : "bg-[#E2E8F0]"
                    }`}
                  />

                  {/* Highlights Grid */}
                  <ul className="grid gap-3.5 sm:grid-cols-2">
                    {track.highlights.map((item) => (
                      <li
                        key={item}
                        className={`flex items-center gap-3 rounded-xl border px-3.5 py-3 text-sm font-medium ${
                          isOnline || isDark
                            ? "border-white/10 bg-white/[0.04] text-slate-100"
                            : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
                        }`}
                      >
                        <span
                          className={`flex h-5 w-5 shrink-0 items-center justify-center rounded-full ${
                            isOnline || isDark
                              ? "bg-[#F39924]/20 text-[#F39924]"
                              : "bg-[#F39924]/15 text-[#B6630F]"
                          }`}
                        >
                          <Check className="h-3.5 w-3.5" aria-hidden="true" />
                        </span>
                        <span>{item}</span>
                      </li>
                    ))}
                  </ul>
                </div>

                {/* Action Footer */}
                <div className="mt-8 flex items-center justify-between gap-4">
                  <Link
                    to={track.ctaLink}
                    className={`inline-flex min-h-[44px] items-center gap-2 rounded-xl px-5 py-2.5 text-sm font-semibold transition-all ${
                      isOnline
                        ? "bg-[#F39924] text-[#071A2B] hover:bg-[#ffa838]"
                        : isDark
                        ? "border border-[#F39924]/50 bg-[#F39924]/10 text-[#F39924] hover:bg-[#F39924] hover:text-[#071A2B]"
                        : "bg-[#071A2B] text-white hover:bg-[#133B5D]"
                    }`}
                  >
                    <span>{track.ctaLabel}</span>
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </div>
              </motion.article>
            );
          })}
        </div>
      </div>
    </section>
  );
}
