import { Link } from "react-router-dom";
import { motion, useReducedMotion } from "framer-motion";
import { ArrowRight, BookOpen, Briefcase, Code2, TrendingUp } from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const GROWTH_STEPS = [
  { label: "Learn", icon: BookOpen, offsetClass: "lg:mt-16" },
  { label: "Build", icon: Code2, offsetClass: "lg:mt-10" },
  { label: "Prepare", icon: Briefcase, offsetClass: "lg:mt-5" },
  { label: "Grow", icon: TrendingUp, offsetClass: "lg:mt-0" },
];

const EASE = [0.22, 1, 0.36, 1];

export default function CTASection() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  return (
    <section
      aria-labelledby="about-cta-heading"
      className={`border-t transition-colors duration-300 ${
        isDark
          ? "border-white/10 bg-[#071A2B] text-white"
          : "border-[#E2E8F0] bg-white text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 py-16 sm:px-6 sm:py-20 lg:px-8">
        <motion.div
          initial={shouldReduceMotion ? false : { opacity: 0, y: 18 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 0.25 }}
          transition={{ duration: 0.5, ease: EASE }}
          className="relative overflow-hidden rounded-3xl border border-white/10 bg-[#0F2E49] p-8 text-white shadow-[0_24px_64px_rgba(7,26,43,0.28)] sm:p-12 lg:p-14"
        >
          <div className="relative z-10 grid gap-10 lg:grid-cols-12 lg:items-center">
            {/* Left: Headline & Primary Conversion Actions */}
            <div className="lg:col-span-6">
              <p className="font-mono text-xs font-semibold uppercase tracking-[0.2em] text-[#F39924]">
                Start Your Journey
              </p>
              <h2
                id="about-cta-heading"
                className="mt-3 max-w-xl font-display text-3xl font-bold tracking-tight text-white sm:text-4xl lg:text-[2.65rem] lg:leading-[1.1]"
              >
                Your line starts at zero.{" "}
                <span className="text-[#F39924]">
                  It doesn&apos;t have to stay there.
                </span>
              </h2>
              <p className="mt-4 max-w-lg text-base leading-relaxed text-slate-300">
                Explore structured programs or speak with a mentor to map out the right
                next step for your career.
              </p>

              <div className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center">
                <Link
                  to="/upskill-program"
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-xl bg-[#F39924] px-6 py-3.5 text-sm font-semibold text-[#071A2B] transition-all hover:bg-[#ffa838]"
                >
                  <span>Explore Programs</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </Link>
                <Link
                  to="/contact"
                  className="inline-flex min-h-[48px] items-center justify-center rounded-xl border border-white/25 bg-white/5 px-6 py-3.5 text-sm font-semibold text-white transition-all hover:border-white/50 hover:bg-white/10"
                >
                  Talk to a Mentor
                </Link>
              </div>
            </div>

            {/* Right: Ascending Career-Growth Illustration (Learn -> Build -> Prepare -> Grow) */}
            <div className="relative lg:col-span-6">
              <div className="relative rounded-2xl border border-white/10 bg-[#071A2B]/75 p-5 sm:p-6">
                {/* Connecting SVG Trajectory */}
                <svg
                  aria-hidden="true"
                  viewBox="0 0 420 96"
                  fill="none"
                  className="pointer-events-none mb-2 hidden h-16 w-full lg:block"
                >
                  <line
                    x1="28"
                    y1="82"
                    x2="392"
                    y2="82"
                    stroke="rgba(255,255,255,0.12)"
                    strokeWidth="1"
                    strokeDasharray="4 5"
                  />
                  <motion.path
                    d="M 28 80 C 110 74, 175 56, 250 40 C 315 26, 355 18, 392 14"
                    stroke="#F39924"
                    strokeWidth="2.5"
                    strokeLinecap="round"
                    initial={shouldReduceMotion ? false : { pathLength: 0, opacity: 0.35 }}
                    whileInView={{ pathLength: 1, opacity: 1 }}
                    viewport={{ once: true, amount: 0.35 }}
                    transition={{ duration: 1, ease: EASE }}
                  />
                  <circle cx="28" cy="80" r="4" fill="#F39924" fillOpacity="0.65" />
                  <circle cx="392" cy="14" r="5" fill="#F39924" />
                </svg>

                {/* Four Ascending Conceptual Steps */}
                <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                  {GROWTH_STEPS.map((step, idx) => {
                    const Icon = step.icon;
                    const isFinal = idx === GROWTH_STEPS.length - 1;

                    return (
                      <motion.div
                        key={step.label}
                        initial={shouldReduceMotion ? false : { opacity: 0, y: 14 }}
                        whileInView={{ opacity: 1, y: 0 }}
                        viewport={{ once: true, amount: 0.3 }}
                        transition={{
                          duration: 0.42,
                          delay: shouldReduceMotion ? 0 : idx * 0.1,
                          ease: EASE,
                        }}
                        className={`flex flex-col items-start justify-between rounded-xl border p-3.5 ${
                          step.offsetClass
                        } ${
                          isFinal
                            ? "border-[#F39924]/70 bg-[#133B5D]"
                            : "border-white/10 bg-[#0F2E49]/90"
                        }`}
                      >
                        <span
                          className={`flex h-9 w-9 items-center justify-center rounded-lg ${
                            isFinal
                              ? "bg-[#F39924] text-[#071A2B]"
                              : "bg-white/10 text-[#F39924]"
                          }`}
                        >
                          <Icon className="h-4 w-4" aria-hidden="true" />
                        </span>
                        <div className="mt-4">
                          <span className="font-mono text-[10px] uppercase tracking-[0.14em] text-slate-400">
                            0{idx + 1}
                          </span>
                          <p className="font-display text-sm font-bold text-white">
                            {step.label}
                          </p>
                        </div>
                      </motion.div>
                    );
                  })}
                </div>
              </div>
            </div>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
