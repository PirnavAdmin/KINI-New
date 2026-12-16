import { useState } from "react";
import { Link } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { ArrowUpRight, Plus } from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const FACTUAL_FAQS = [
  {
    q: "What is Kini Edx Hub?",
    a: "It is a modern learning platform for AI, software development, and job-ready industry skills.",
  },
  {
    q: "Do you provide placement assistance?",
    a: "Yes, we provide resume building, mock interviews, and job referrals.",
  },
  {
    q: "Do I need prior coding experience?",
    a: "No, foundational tracks start from the basics and gradually move to advanced topics.",
  },
  {
    q: "Are real projects included?",
    a: "Yes, courses include real-world industry projects to help build your portfolio.",
  },
];

export default function HomeFAQ() {
  const [openIndex, setOpenIndex] = useState(0);
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  return (
    <section
      id="faq"
      aria-labelledby="faq-heading"
      className={`border-t py-16 transition-colors sm:py-20 ${
        isDark
          ? "border-white/10 bg-[#071A2B] text-white"
          : "border-[#E2E8F0] bg-white text-[#0F172A]"
      }`}
    >
      <div className="mx-auto grid max-w-[1400px] grid-cols-1 items-start gap-10 px-4 sm:px-6 lg:grid-cols-12 lg:gap-12 lg:px-8">
        {/* LEFT (5 cols): Editorial Lead & Support Action */}
        <div className="lg:col-span-5">
          <p
            className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            Frequently Asked Questions
          </p>
          <h2
            id="faq-heading"
            className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
            style={{ textWrap: "balance" }}
          >
            Common Questions
          </h2>
          <p className={`mt-3 max-w-md text-sm leading-relaxed sm:text-base ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
            Clear answers about how our live cohorts, real-world projects, and placement support work.
          </p>

          <Link
            to="/contact"
            className={`mt-6 inline-flex min-h-[44px] items-center gap-2 rounded-full border px-5 py-2.5 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:text-sm ${
              isDark
                ? "border-white/20 bg-white/[0.04] text-white hover:border-white/40 hover:bg-white/10"
                : "border-[#CBD5E1] bg-[#FAF9F6] text-[#133B5D] hover:border-[#133B5D]"
            }`}
          >
            <span>Still have questions? Contact our team</span>
            <ArrowUpRight className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
          </Link>
        </div>

        {/* RIGHT (7 cols): Compact Editorial Accordion */}
        <div
          className={`divide-y rounded-2xl border lg:col-span-7 ${
            isDark
              ? "divide-white/10 border-white/10 bg-[#0F2E49]"
              : "divide-[#E2E8F0] border-[#E2E8F0] bg-[#FAF9F6]"
          }`}
        >
          {FACTUAL_FAQS.map((item, index) => {
            const isOpen = openIndex === index;
            const panelId = `home-faq-panel-${index}`;
            const buttonId = `home-faq-button-${index}`;
            return (
              <div key={item.q}>
                <h3>
                  <button
                    id={buttonId}
                    type="button"
                    aria-expanded={isOpen}
                    aria-controls={panelId}
                    onClick={() => setOpenIndex(isOpen ? null : index)}
                    className={`flex min-h-[56px] w-full items-center justify-between gap-4 px-5 py-4 text-left font-display text-base font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:px-6 ${
                      isOpen
                        ? isDark
                          ? "text-[#F39924]"
                          : "text-[#133B5D]"
                        : isDark
                          ? "text-white hover:text-slate-200"
                          : "text-[#0F172A] hover:text-[#133B5D]"
                    }`}
                  >
                    <span>{item.q}</span>
                    <span
                      className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full transition-colors ${
                        isOpen
                          ? "bg-[#F39924] text-[#071A2B]"
                          : isDark
                            ? "bg-white/10 text-[#F39924]"
                            : "bg-white text-[#133B5D]"
                      }`}
                    >
                      <Plus
                        className={`h-4 w-4 transition-transform duration-200 ${
                          isOpen ? "rotate-45" : ""
                        }`}
                        aria-hidden="true"
                      />
                    </span>
                  </button>
                </h3>

                <AnimatePresence initial={false}>
                  {isOpen && (
                    <motion.div
                      id={panelId}
                      role="region"
                      aria-labelledby={buttonId}
                      className="overflow-hidden"
                      initial={shouldReduceMotion ? false : { opacity: 0, height: 0 }}
                      animate={{ opacity: 1, height: "auto" }}
                      exit={shouldReduceMotion ? undefined : { opacity: 0, height: 0 }}
                      transition={{ duration: 0.22, ease: [0.22, 1, 0.36, 1] }}
                    >
                      <p
                        className={`px-5 pb-5 pr-12 text-sm leading-relaxed sm:px-6 ${
                          isDark ? "text-slate-300" : "text-[#475569]"
                        }`}
                      >
                        {item.a}
                      </p>
                    </motion.div>
                  )}
                </AnimatePresence>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
