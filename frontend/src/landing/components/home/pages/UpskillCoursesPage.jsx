import { Suspense, lazy, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { motion, useReducedMotion } from "framer-motion";
import {
  ArrowRight,
  BookOpen,
  Briefcase,
  ChevronRight,
  Code2,
  FolderGit2,
  GraduationCap,
  MessageCircle,
  Users,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import PublicCourseCatalog from "../components/FeaturedCourses";

const Footer = lazy(() => import("@landing-shared/components/Footer"));
const EnquiryWidget = lazy(() => import("./EnquiryWidget"));

const EASE = [0.22, 1, 0.36, 1];

const LEARNING_HIGHLIGHTS = [
  {
    icon: BookOpen,
    title: "Industry-Relevant Courses",
    desc: "Structured tracks aligned with current engineering stacks.",
  },
  {
    icon: Users,
    title: "Expert Mentor Guidance",
    desc: "Learn directly from experienced practitioners.",
  },
  {
    icon: Code2,
    title: "Hands-on Projects",
    desc: "Apply every concept through practical builds.",
  },
  {
    icon: Briefcase,
    title: "Placement Support",
    desc: "Resume reviews, mocks, and hiring opportunities.",
  },
];

const UPSKILL_BENEFITS = [
  {
    icon: GraduationCap,
    title: "Live Mentor-Led Cohorts",
    desc: "Interactive sessions led by working engineers and domain practitioners.",
  },
  {
    icon: FolderGit2,
    title: "Production-Grade Projects",
    desc: "Apply concepts through structured real-world builds and code reviews.",
  },
  {
    icon: Briefcase,
    title: "Structured Internship Path",
    desc: "Transition from guided training into hands-on project internships.",
  },
  {
    icon: Users,
    title: "Dedicated Placement Support",
    desc: "Resume reviews, mock interviews, and employer connect assistance.",
  },
];

export default function UpskillCoursesPage() {
  const { isDark } = useThemeContext();
  const reduceMotion = useReducedMotion();
  const [enquiryOpen, setEnquiryOpen] = useState(false);
  const triggerRef = useRef(null);

  const handleOpenEnquiry = (...args) => {
    const triggerEl = args[1] || null;
    triggerRef.current = triggerEl || document.activeElement;
    setEnquiryOpen(true);
  };

  const handleCloseEnquiry = () => {
    setEnquiryOpen(false);
    window.requestAnimationFrame(() => {
      triggerRef.current?.focus?.();
      triggerRef.current = null;
    });
  };

  const scrollToExplorer = () => {
    const el = document.getElementById("course-explorer");
    if (el) {
      el.scrollIntoView({ behavior: reduceMotion ? "auto" : "smooth", block: "start" });
    }
  };

  return (
    <>
      <Seo
        title="Upskill Courses | Kini Edx Hub"
        description="Explore KINI's industry-relevant, mentor-led courses designed to build real skills, practical experience and career opportunities."
        path="/upskill-program"
      />
      <Navbar />

      <main
        id="main-content"
        className={`transition-colors ${
          isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
        }`}
      >
        {/* Section 01: Compact Cinematic Hero */}
        <section
          aria-labelledby="courses-hero-heading"
          className="relative overflow-hidden bg-[#071A2B] pt-24 pb-12 sm:pt-28 sm:pb-16 lg:min-h-[450px] lg:flex lg:items-center"
        >
          <motion.img
            src="/assets/courses/courses-hero.jpg"
            alt="Learners collaborating on laptops in a modern technology classroom"
            initial={reduceMotion ? false : { scale: 1.05, opacity: 0.85 }}
            animate={{ scale: 1, opacity: 1 }}
            transition={{ duration: 0.9, ease: EASE }}
            className="absolute inset-0 h-full w-full object-cover object-right"
          />
          <div
            aria-hidden="true"
            className="absolute inset-0"
            style={{
              background:
                "linear-gradient(90deg, rgba(7,26,43,0.96) 0%, rgba(7,26,43,0.88) 46%, rgba(7,26,43,0.42) 100%)",
            }}
          />
          <div
            aria-hidden="true"
            className="absolute inset-x-0 bottom-0 h-20 bg-gradient-to-t from-[#071A2B] to-transparent"
          />

          <div className="relative z-10 mx-auto w-full max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="max-w-2xl">
              <nav aria-label="Breadcrumb" className="mb-4 flex items-center gap-1.5 text-xs text-slate-300">
                <Link
                  to="/"
                  className="transition-colors hover:text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] rounded"
                >
                  Home
                </Link>
                <ChevronRight className="h-3.5 w-3.5 text-slate-400" aria-hidden="true" />
                <span className="font-medium text-[#F39924]" aria-current="page">
                  Courses
                </span>
              </nav>

              <motion.p
                initial={reduceMotion ? false : { opacity: 0, y: 12 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.45, ease: EASE }}
                className="font-mono text-xs font-semibold uppercase tracking-[0.2em] text-[#F39924]"
              >
                Upskill Program
              </motion.p>

              <div className="mt-3 overflow-hidden">
                <motion.h1
                  id="courses-hero-heading"
                  initial={reduceMotion ? false : { y: "100%", opacity: 0 }}
                  animate={{ y: "0%", opacity: 1 }}
                  transition={{ duration: 0.65, delay: reduceMotion ? 0 : 0.08, ease: EASE }}
                  className="font-display text-3xl font-bold tracking-tight text-white sm:text-5xl lg:leading-[1.08]"
                  style={{ textWrap: "balance" }}
                >
                  Master Skills That{" "}
                  <span className="text-[#F39924]">Launch Careers.</span>
                </motion.h1>
              </div>

              <motion.p
                initial={reduceMotion ? false : { opacity: 0, y: 14 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.5, delay: reduceMotion ? 0 : 0.18, ease: EASE }}
                className="mt-4 max-w-xl text-base leading-relaxed text-slate-200 sm:text-lg"
              >
                Industry-relevant, mentor-led courses designed to build real skills, practical experience and career opportunities.
              </motion.p>

              <motion.div
                initial={reduceMotion ? false : { opacity: 0, y: 14 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.5, delay: reduceMotion ? 0 : 0.26, ease: EASE }}
                className="mt-7 flex flex-wrap items-center gap-3.5"
              >
                <button
                  type="button"
                  onClick={scrollToExplorer}
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full bg-[#F39924] px-6 py-2.5 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Browse Courses</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <button
                  type="button"
                  onClick={(e) => handleOpenEnquiry(null, e.currentTarget)}
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full border border-white/25 bg-[#071A2B]/65 px-6 py-2.5 text-sm font-semibold text-white transition-colors hover:border-white/50 hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Talk to an Advisor</span>
                </button>
              </motion.div>
            </div>
          </div>
        </section>

        {/* Section 02: Compact Learning Highlights Strip */}
        <section
          aria-label="Course Highlights"
          className={`border-b transition-colors ${
            isDark
              ? "border-white/10 bg-[#0F2E49] text-white"
              : "border-[#E2E8F0] bg-white text-[#0F172A]"
          }`}
        >
          <div className="mx-auto max-w-[1400px] px-4 py-6 sm:px-6 lg:px-8">
            <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4 lg:gap-0 lg:divide-x lg:divide-slate-200/20">
              {LEARNING_HIGHLIGHTS.map((item, idx) => {
                const Icon = item.icon;
                return (
                  <motion.div
                    key={item.title}
                    initial={reduceMotion ? false : { opacity: 0, y: 10 }}
                    whileInView={{ opacity: 1, y: 0 }}
                    viewport={{ once: true, amount: 0.25 }}
                    transition={{ duration: 0.4, delay: reduceMotion ? 0 : idx * 0.06, ease: EASE }}
                    className={`flex items-start gap-3.5 lg:px-6 first:lg:pl-0 last:lg:pr-0 ${
                      !isDark ? "lg:border-[#E2E8F0]" : ""
                    }`}
                  >
                    <span
                      className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${
                        isDark
                          ? "bg-[#071A2B] text-[#F39924]"
                          : "bg-[#F39924]/15 text-[#B6630F]"
                      }`}
                    >
                      <Icon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <div>
                      <h2 className="font-display text-sm font-semibold">{item.title}</h2>
                      <p
                        className={`mt-1 text-xs leading-relaxed ${
                          isDark ? "text-slate-300" : "text-[#475569]"
                        }`}
                      >
                        {item.desc}
                      </p>
                    </div>
                  </motion.div>
                );
              })}
            </div>
          </div>
        </section>

        {/* Section 03: Interactive Live Course Explorer */}
        <PublicCourseCatalog
          eyebrow="Course Explorer"
          showResultCount
          variant="courses"
          onOpenModal={handleOpenEnquiry}
        />

        {/* Section 04: Why Upskill with KINI? */}
        <section
          aria-labelledby="why-upskill-heading"
          className={`py-14 sm:py-20 transition-colors ${
            isDark ? "bg-[#071A2B] text-white" : "bg-white text-[#0F172A]"
          }`}
        >
          <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="grid grid-cols-1 items-center gap-10 lg:grid-cols-12 lg:gap-12">
              <motion.div
                initial={reduceMotion ? false : { opacity: 0, y: 16 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, amount: 0.2 }}
                transition={{ duration: 0.55, ease: EASE }}
                className="lg:col-span-5"
              >
                <div className="overflow-hidden rounded-2xl border border-slate-200/20">
                  <img
                    src="/assets/courses/courses-learning.jpg"
                    alt="Learners collaborating over code and project notes"
                    loading="lazy"
                    decoding="async"
                    className="aspect-[4/3] w-full object-cover"
                  />
                </div>
              </motion.div>

              <div className="lg:col-span-7">
                <p
                  className={`font-mono text-xs font-semibold uppercase tracking-[0.18em] ${
                    isDark ? "text-[#F39924]" : "text-[#B6630F]"
                  }`}
                >
                  Why Upskill with KINI?
                </p>
                <h2
                  id="why-upskill-heading"
                  className="mt-3 font-display text-2xl font-bold tracking-tight sm:text-4xl"
                  style={{ textWrap: "balance" }}
                >
                  A practical and career-focused learning experience.
                </h2>

                <div className="mt-8 grid grid-cols-1 gap-4 sm:grid-cols-2">
                  {UPSKILL_BENEFITS.map((benefit, idx) => {
                    const Icon = benefit.icon;
                    return (
                      <motion.div
                        key={benefit.title}
                        initial={reduceMotion ? false : { opacity: 0, y: 12 }}
                        whileInView={{ opacity: 1, y: 0 }}
                        viewport={{ once: true, amount: 0.2 }}
                        transition={{
                          duration: 0.4,
                          delay: reduceMotion ? 0 : idx * 0.06,
                          ease: EASE,
                        }}
                        className={`rounded-2xl border p-5 transition-colors ${
                          isDark
                            ? "border-white/10 bg-[#0F2E49] hover:border-white/25"
                            : "border-[#E2E8F0] bg-[#FAF9F6] hover:border-[#133B5D]/30"
                        }`}
                      >
                        <div
                          className={`flex h-10 w-10 items-center justify-center rounded-xl ${
                            isDark
                              ? "bg-[#071A2B] text-[#F39924]"
                              : "bg-[#133B5D]/10 text-[#133B5D]"
                          }`}
                        >
                          <Icon className="h-5 w-5" aria-hidden="true" />
                        </div>
                        <h3 className="mt-4 font-display text-base font-semibold">
                          {benefit.title}
                        </h3>
                        <p
                          className={`mt-1.5 text-sm leading-relaxed ${
                            isDark ? "text-slate-300" : "text-[#475569]"
                          }`}
                        >
                          {benefit.desc}
                        </p>
                      </motion.div>
                    );
                  })}
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Section 05: Compact Cinematic Final CTA */}
        <section
          aria-labelledby="courses-cta-heading"
          className="relative overflow-hidden bg-[#071A2B] py-14 sm:py-16"
        >
          <img
            src="/assets/courses/courses-cta.jpg"
            alt="Modern glass corporate technology campus atrium at twilight"
            loading="lazy"
            decoding="async"
            className="absolute inset-0 h-full w-full object-cover"
          />
          <div
            aria-hidden="true"
            className="absolute inset-0"
            style={{
              background:
                "linear-gradient(90deg, rgba(7,26,43,0.94) 0%, rgba(7,26,43,0.86) 60%, rgba(19,59,93,0.78) 100%)",
            }}
          />

          <div className="relative z-10 mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col justify-between gap-6 lg:flex-row lg:items-center">
              <div className="max-w-2xl">
                <h2
                  id="courses-cta-heading"
                  className="font-display text-2xl font-bold tracking-tight text-white sm:text-3xl"
                  style={{ textWrap: "balance" }}
                >
                  Not sure which course fits your{" "}
                  <span className="text-[#F39924]">goal?</span>
                </h2>
                <p className="mt-2 text-base text-slate-200">
                  Speak with our advisors to explore your learning options.
                </p>
              </div>

              <div className="flex flex-wrap items-center gap-3.5">
                <button
                  type="button"
                  onClick={(e) => handleOpenEnquiry(null, e.currentTarget)}
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full bg-[#F39924] px-6 py-2.5 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Talk to an Advisor</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <a
                  href="https://wa.me/919000198239"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full border border-white/25 bg-[#071A2B]/65 px-6 py-2.5 text-sm font-semibold text-white transition-colors hover:border-white/50 hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <MessageCircle className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Connect on WhatsApp</span>
                </a>
              </div>
            </div>
          </div>
        </section>
      </main>

      <Suspense fallback={null}>
        <Footer compact />
      </Suspense>

      <Suspense fallback={null}>
        <EnquiryWidget
          isOpen={enquiryOpen}
          onClose={handleCloseEnquiry}
          variant="courses"
        />
      </Suspense>
    </>
  );
}
