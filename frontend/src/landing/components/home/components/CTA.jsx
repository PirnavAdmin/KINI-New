import { memo } from "react";
import { Link } from "react-router-dom";
import { motion, useReducedMotion } from "framer-motion";
import { ArrowRight, MessageSquare } from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const PATH_MILESTONES = [
  { label: "01 · Live Cohort", x: 36, y: 120 },
  { label: "02 · Real Projects", x: 132, y: 78 },
  { label: "03 · Internship", x: 228, y: 52 },
  { label: "04 · Career Ready", x: 324, y: 24 },
];

const CTA = memo(function CTA({ onOpenEnquiry }) {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  return (
    <section
      aria-labelledby="final-cta-heading"
      className={`border-t py-14 transition-colors sm:py-16 ${
        isDark
          ? "border-white/10 bg-[#0B2237] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 items-center gap-8 rounded-3xl border border-white/12 bg-[#071A2B] p-7 text-white shadow-xl sm:p-10 lg:grid-cols-12 lg:gap-12 lg:p-12">
          {/* LEFT (7 cols): Editorial Headline & Preserved Actions */}
          <div className="lg:col-span-7">
            <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
              Ready to Begin
            </p>
            <h2
              id="final-cta-heading"
              className="mt-3 max-w-xl font-display text-3xl font-bold tracking-tight sm:text-4xl lg:text-[2.65rem]"
              style={{ textWrap: "balance" }}
            >
              Take the next step in your{" "}
              <span className="text-[#F39924]">engineering career.</span>
            </h2>
            <p className="mt-4 max-w-xl text-base leading-relaxed text-slate-300">
              Explore our live cohort programs or speak with a KINI program advisor to find the right learning path for your goals.
            </p>

            <div className="mt-7 flex flex-wrap items-center gap-3.5">
              <Link
                to="/programs"
                className="group inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
              >
                <span>Explore Programs</span>
                <ArrowRight
                  className="h-4 w-4 transition-transform duration-200 group-hover:translate-x-1"
                  aria-hidden="true"
                />
              </Link>

              {onOpenEnquiry ? (
                <button
                  type="button"
                  onClick={onOpenEnquiry}
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-7 py-3 text-sm font-semibold text-white transition-colors hover:border-white/45 hover:bg-white/12 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Talk to an Advisor</span>
                </button>
              ) : (
                <Link
                  to="/contact"
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-7 py-3 text-sm font-semibold text-white transition-colors hover:border-white/45 hover:bg-white/12 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Talk to an Advisor</span>
                </Link>
              )}
            </div>
          </div>

          {/* RIGHT (5 cols): Lightweight Animated SVG Career Progression Arc */}
          <div className="rounded-2xl border border-white/10 bg-[#0F2E49] p-5 sm:p-6 lg:col-span-5">
            <div className="flex items-center justify-between font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
              <span>Structured Career Path</span>
              <span className="text-slate-400">4 Stages</span>
            </div>

            <svg
              viewBox="0 0 360 150"
              className="mt-3 h-36 w-full overflow-visible"
              aria-hidden="true"
            >
              <path
                d="M 36 120 Q 132 78, 228 52 T 324 24"
                fill="none"
                stroke="rgba(255,255,255,0.14)"
                strokeWidth="2.5"
                strokeDasharray="4 4"
              />
              <motion.path
                d="M 36 120 Q 132 78, 228 52 T 324 24"
                fill="none"
                stroke="#F39924"
                strokeWidth="2.5"
                strokeLinecap="round"
                initial={shouldReduceMotion ? { pathLength: 1 } : { pathLength: 0.15 }}
                whileInView={{ pathLength: 1 }}
                viewport={{ once: true, amount: 0.3 }}
                transition={{ duration: 1.1, ease: [0.22, 1, 0.36, 1] }}
              />
              {PATH_MILESTONES.map((node, idx) => (
                <g key={node.label}>
                  <circle
                    cx={node.x}
                    cy={node.y}
                    r={idx === PATH_MILESTONES.length - 1 ? 6 : 4.5}
                    fill={idx === PATH_MILESTONES.length - 1 ? "#F39924" : "#071A2B"}
                    stroke="#F39924"
                    strokeWidth="2"
                  />
                </g>
              ))}
            </svg>

            <div className="mt-2 grid grid-cols-2 gap-2 font-mono text-[11px] text-slate-200">
              {PATH_MILESTONES.map((node) => (
                <div
                  key={node.label}
                  className="rounded-lg border border-white/10 bg-[#071A2B]/80 px-2.5 py-1.5"
                >
                  {node.label}
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
});

export default CTA;
