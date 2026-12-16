import { Suspense, lazy, useCallback, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  ArrowRight,
  BarChart3,
  Brain,
  Briefcase,
  Building2,
  CheckCircle2,
  ChevronRight,
  Cloud,
  Code2,
  Flag,
  Globe2,
  GraduationCap,
  Headphones,
  Layers,
  MessageSquare,
  Rocket,
  ShieldAlert,
  Target,
  Users,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const Footer = lazy(() => import("@landing-shared/components/Footer"));
const EnquiryWidget = lazy(() => import("./EnquiryWidget"));

const EASE = [0.22, 1, 0.36, 1];

const HERO_HIGHLIGHTS = [
  {
    icon: CheckCircle2,
    title: "Live & Hands-on",
    sub: "Real-time learning with practical application",
  },
  {
    icon: Target,
    title: "Industry Aligned",
    sub: "Curriculum mapped to your tech stack",
  },
  {
    icon: Rocket,
    title: "Project Delivered",
    sub: "A project your team owns at the end",
  },
];

const TECHNOLOGY_DOMAINS = [
  {
    id: "fullstack",
    icon: Code2,
    label: "Full-Stack Web Development",
    summary:
      "Cohort training scoped to modern web application architecture, APIs, and production code practices.",
  },
  {
    id: "cloud",
    icon: Cloud,
    label: "Cloud & DevOps",
    summary:
      "Practical cloud workflows, deployment pipelines, and sandboxed infrastructure labs.",
  },
  {
    id: "data",
    icon: BarChart3,
    label: "Data Science & Analytics",
    summary:
      "Applied data engineering, analytics workflows, and measurable reporting pipelines.",
  },
  {
    id: "ai",
    icon: Brain,
    label: "Artificial Intelligence & ML",
    summary:
      "Structured machine learning foundations and applied AI implementation tailored to team goals.",
  },
  {
    id: "security",
    icon: ShieldAlert,
    label: "Cybersecurity Fundamentals",
    summary:
      "Core security awareness, secure engineering practices, and practical defense exercises.",
  },
  {
    id: "qa",
    icon: CheckCircle2,
    label: "QA & Test Automation",
    summary:
      "Automated verification suites, release quality checkpoints, and maintainable test frameworks.",
  },
];

const CURRICULUM_MODULES = [
  {
    id: "foundations",
    step: "01",
    icon: Layers,
    title: "Foundations",
    detail:
      "Core programming, tooling setup, and the shared vocabulary every track builds on.",
  },
  {
    id: "deep-dive",
    step: "02",
    icon: Target,
    title: "Domain Deep-Dive",
    detail:
      "Hands-on modules in the chosen technology domain, sequenced from fundamentals to applied patterns.",
  },
  {
    id: "applied",
    step: "03",
    icon: Code2,
    title: "Applied Systems",
    detail:
      "Real project structures, version control workflows, and code review practice.",
  },
  {
    id: "capstone",
    step: "04",
    icon: Flag,
    title: "Capstone & Handover",
    detail:
      "A supervised project mirroring the client's actual stack, presented to stakeholders at close.",
  },
];

const METHODOLOGY_ITEMS = [
  {
    icon: Users,
    title: "Practitioner-Led Sessions",
    text: "Instructor-led sessions paired with guided hands-on labs",
  },
  {
    icon: Target,
    title: "Daily Checkpoints",
    text: "Daily checkpoints so gaps get caught before they compound",
  },
  {
    icon: Layers,
    title: "Stack-Mapped Curriculum",
    text: "Curriculum mapped directly to the client's tech stack and tooling",
  },
  {
    icon: CheckCircle2,
    title: "Post-Training Reference",
    text: "Recorded sessions and reference material for post-training review",
  },
];

const DELIVERY_MODES = [
  {
    id: "online",
    icon: Globe2,
    title: "Online",
    summary: "Live virtual classrooms",
    detail:
      "Live virtual classrooms with shared lab environments and screen-share debugging.",
  },
  {
    id: "offline",
    icon: Building2,
    title: "Offline",
    summary: "On-site at your facility",
    detail:
      "On-site delivery at the client's facility with in-person lab support.",
  },
  {
    id: "hybrid",
    icon: Users,
    title: "Hybrid",
    summary: "Online + scheduled on-site labs",
    detail:
      "Live instruction online, paired with scheduled on-site lab and review days.",
  },
];

const LAB_REQUIREMENTS = [
  "Per-participant development environment with domain-specific tooling pre-installed",
  "Shared version control workspace for collaborative exercises",
  "Sandboxed cloud environments for infrastructure and deployment modules",
];

const ASSESSMENT_ITEMS = [
  "Module-end checkpoints to confirm concepts before moving forward",
  "A graded capstone project reviewed against role-relevant criteria",
  "A completion report shared with the client's L&D or engineering lead",
];

const WHY_KITS = [
  { icon: GraduationCap, text: "Practitioner-led training" },
  { icon: Briefcase, text: "Industry-grade projects" },
  { icon: Layers, text: "Flexible engagement models" },
  { icon: BarChart3, text: "Measurable outcomes & reports" },
  { icon: Users, text: "Scalable for teams of any size" },
];

const TRUST_BAR = [
  { icon: Code2, label: "Customized for your stack" },
  { icon: Users, label: "Expert trainers from industry" },
  { icon: Rocket, label: "Hands-on from day one" },
  { icon: Briefcase, label: "Project you can showcase" },
  { icon: Headphones, label: "Support beyond the program" },
];

export default function CorporateTraining() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  const [selectedDomainIdx, setSelectedDomainIdx] = useState(0);
  const [selectedModuleIdx, setSelectedModuleIdx] = useState(0);
  const [selectedModeIdx, setSelectedModeIdx] = useState(0);
  const [isEnquiryOpen, setIsEnquiryOpen] = useState(false);

  const domainRefs = useRef([]);
  const moduleRefs = useRef([]);
  const modeRefs = useRef([]);

  const activeDomain = TECHNOLOGY_DOMAINS[selectedDomainIdx];
  const activeModule = CURRICULUM_MODULES[selectedModuleIdx];
  const activeMode = DELIVERY_MODES[selectedModeIdx];

  const handleListKeyDown = useCallback((event, index, length, setIndex, refs) => {
    let next = null;
    if (event.key === "ArrowRight") next = (index + 1) % length;
    else if (event.key === "ArrowLeft") next = (index - 1 + length) % length;
    else if (event.key === "Home") next = 0;
    else if (event.key === "End") next = length - 1;

    if (next !== null) {
      event.preventDefault();
      setIndex(next);
      refs.current[next]?.focus();
    }
  }, []);

  const scrollToCurriculum = useCallback(() => {
    const target = document.getElementById("module-curriculum");
    if (!target) return;
    target.scrollIntoView({
      behavior: shouldReduceMotion ? "auto" : "smooth",
      block: "start",
    });
  }, [shouldReduceMotion]);

  const revealProps = (delay = 0) =>
    shouldReduceMotion
      ? {}
      : {
          initial: { opacity: 0, y: 20 },
          whileInView: { opacity: 1, y: 0 },
          viewport: { once: true, amount: 0.12 },
          transition: { duration: 0.55, delay, ease: EASE },
        };

  return (
    <div
      className={`min-h-screen transition-colors duration-300 ${
        isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <Seo
        title="Corporate Training"
        description="Structured corporate technology upskilling cohorts scoped to your team's stack, delivered by working practitioners with a real capstone handover."
        path="/corporate-training"
      />
      <Navbar />

      <main id="main-content">
        {/* Section 01 & 02 — Cinematic Hero + Training Highlights */}
        <section
          aria-labelledby="corporate-hero-heading"
          className="relative overflow-hidden bg-[#071A2B] text-white"
        >
          {/* Full-bleed Workshop Photography */}
          <div aria-hidden="true" className="pointer-events-none absolute inset-0">
            <motion.img
              src="/assets/corporate/corp-hero.jpg"
              alt=""
              width={1920}
              height={1080}
              loading="eager"
              fetchPriority="high"
              initial={shouldReduceMotion ? false : { scale: 1.04 }}
              animate={{ scale: 1 }}
              transition={{ duration: shouldReduceMotion ? 0.01 : 1.2, ease: EASE }}
              className="h-full w-full object-cover object-[74%_25%] brightness-[1.15] sm:object-[68%_center]"
            />
            <div
              className="absolute inset-0"
              style={{
                background:
                  "linear-gradient(96deg, rgba(7, 26, 43, 0.96) 0%, rgba(7, 26, 43, 0.86) 42%, rgba(7, 26, 43, 0.36) 76%, rgba(7, 26, 43, 0.25) 100%)",
              }}
            />
            <div
              className="absolute inset-0"
              style={{
                background:
                  "linear-gradient(180deg, rgba(7, 26, 43, 0.35) 0%, rgba(7, 26, 43, 0) 25%, rgba(7, 26, 43, 0.72) 82%, rgba(7, 26, 43, 0.96) 100%)",
              }}
            />
          </div>

          <div className="relative z-10 mx-auto max-w-[1400px] px-4 pt-8 pb-8 sm:px-6 sm:pt-12 sm:pb-10 lg:px-8 lg:pt-14">
            {/* Breadcrumb */}
            <nav
              aria-label="Breadcrumb"
              className="mb-5 flex flex-wrap items-center gap-2 text-xs text-slate-300"
            >
              <Link to="/" className="transition-colors hover:text-white">
                Home
              </Link>
              <ChevronRight className="h-3.5 w-3.5 text-slate-500" aria-hidden="true" />
              <Link to="/programs" className="transition-colors hover:text-white">
                Programs
              </Link>
              <ChevronRight className="h-3.5 w-3.5 text-slate-500" aria-hidden="true" />
              <span className="font-medium text-[#F39924]" aria-current="page">
                Corporate Training
              </span>
            </nav>

            <div className="max-w-2xl py-4 sm:py-6">
              <div className="overflow-hidden">
                <motion.p
                  initial={shouldReduceMotion ? false : { y: 24, opacity: 0 }}
                  animate={{ y: 0, opacity: 1 }}
                  transition={{ duration: shouldReduceMotion ? 0.01 : 0.7, ease: EASE }}
                  className="font-mono text-xs font-semibold uppercase tracking-[0.2em] text-[#F39924]"
                >
                  Corporate Training &middot; KINI Training Program
                </motion.p>
              </div>

              <div className="mt-3 overflow-hidden">
                <motion.h1
                  id="corporate-hero-heading"
                  initial={shouldReduceMotion ? false : { y: 36, opacity: 0 }}
                  animate={{ y: 0, opacity: 1 }}
                  transition={{
                    duration: shouldReduceMotion ? 0.01 : 0.85,
                    delay: shouldReduceMotion ? 0 : 0.1,
                    ease: EASE,
                  }}
                  className="font-display text-[2.2rem] font-bold leading-[1.06] tracking-tight text-white sm:text-5xl lg:text-[3.5rem]"
                  style={{ textWrap: "balance" }}
                >
                  Built for teams,{" "}
                  <span className="relative inline-block text-[#F39924]">
                    not individuals.
                    <svg
                      aria-hidden="true"
                      viewBox="0 0 240 12"
                      preserveAspectRatio="none"
                      className="mt-0.5 block h-2.5 w-full"
                    >
                      <path
                        d="M2 9 C68 2, 168 2, 238 7"
                        fill="none"
                        stroke="#F39924"
                        strokeWidth="3"
                        strokeLinecap="round"
                      />
                    </svg>
                  </span>
                </motion.h1>
              </div>

              <div className="mt-4 overflow-hidden">
                <motion.p
                  initial={shouldReduceMotion ? false : { y: 28, opacity: 0 }}
                  animate={{ y: 0, opacity: 1 }}
                  transition={{
                    duration: shouldReduceMotion ? 0.01 : 0.75,
                    delay: shouldReduceMotion ? 0 : 0.2,
                    ease: EASE,
                  }}
                  className="max-w-xl text-sm leading-relaxed text-slate-200 sm:text-base"
                >
                  Every cohort is scoped to a client&apos;s stack, delivered by working
                  practitioners, and closed out with a real project your team keeps &mdash; not
                  a generic course.
                </motion.p>
              </div>

              <motion.div
                initial={shouldReduceMotion ? false : { y: 24, opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                transition={{
                  duration: shouldReduceMotion ? 0.01 : 0.75,
                  delay: shouldReduceMotion ? 0 : 0.3,
                  ease: EASE,
                }}
                className="mt-7 flex flex-wrap items-center gap-3.5"
              >
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] shadow-[0_12px_28px_-10px_rgba(243,153,36,0.5)] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Enquire for Training</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <button
                  type="button"
                  onClick={scrollToCurriculum}
                  className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-6 py-3 text-sm font-semibold text-white backdrop-blur-sm transition-colors hover:border-white/45 hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                >
                  <span>Explore Curriculum</span>
                </button>
              </motion.div>
            </div>

            {/* Section 02 — Training Highlights Strip */}
            <div className="mt-6 grid grid-cols-1 gap-3 sm:grid-cols-3 lg:mt-8">
              {HERO_HIGHLIGHTS.map((item, idx) => {
                const Icon = item.icon;
                return (
                  <motion.div
                    key={item.title}
                    {...revealProps(idx * 0.08)}
                    className="flex items-start gap-3.5 rounded-xl border border-white/12 bg-[#0F2E49]/75 p-4 backdrop-blur-md"
                  >
                    <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg border border-[#F39924]/30 bg-[#F39924]/15 text-[#F39924]">
                      <Icon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <div>
                      <h2 className="font-display text-sm font-semibold text-white">
                        {item.title}
                      </h2>
                      <p className="mt-0.5 text-xs leading-relaxed text-slate-300">
                        {item.sub}
                      </p>
                    </div>
                  </motion.div>
                );
              })}
            </div>
          </div>
        </section>

        {/* Section 03 — Interactive Technology Domains */}
        <section
          aria-labelledby="tech-domains-heading"
          className="mx-auto max-w-[1400px] px-4 py-12 sm:px-6 sm:py-16 lg:px-8"
        >
          <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
            <div>
              <h2
                id="tech-domains-heading"
                className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
              >
                Technology{" "}
                <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>Domains</span>
              </h2>
              <p
                className={`mt-1.5 text-sm ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                Pick one domain or combine tracks for a mixed cohort.
              </p>
            </div>
          </div>

          <div
            role="tablist"
            aria-label="Corporate technology domains"
            className="mt-6 flex snap-x snap-mandatory gap-3 overflow-x-auto pb-2 lg:grid lg:grid-cols-6 lg:overflow-visible lg:pb-0"
          >
            {TECHNOLOGY_DOMAINS.map((domain, idx) => {
              const Icon = domain.icon;
              const isSelected = idx === selectedDomainIdx;
              return (
                <button
                  key={domain.id}
                  ref={(el) => {
                    domainRefs.current[idx] = el;
                  }}
                  id={`domain-tab-${domain.id}`}
                  type="button"
                  role="tab"
                  aria-selected={isSelected}
                  aria-controls="domain-summary-panel"
                  tabIndex={isSelected ? 0 : -1}
                  onClick={() => setSelectedDomainIdx(idx)}
                  onKeyDown={(e) =>
                    handleListKeyDown(
                      e,
                      idx,
                      TECHNOLOGY_DOMAINS.length,
                      setSelectedDomainIdx,
                      domainRefs
                    )
                  }
                  className={`relative flex min-h-[112px] min-w-[180px] shrink-0 snap-start cursor-pointer flex-col items-start justify-between rounded-xl border p-4 text-left transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] lg:min-w-0 ${
                    isSelected
                      ? "border-[#F39924] bg-[#071A2B] text-white shadow-md"
                      : isDark
                        ? "border-white/12 bg-[#0F2E49] text-slate-200 hover:border-white/30"
                        : "border-[#E2E8F0] bg-white text-[#0F172A] hover:border-[#133B5D]/40"
                  }`}
                >
                  <span
                    className={`flex h-9 w-9 items-center justify-center rounded-lg border ${
                      isSelected
                        ? "border-[#F39924]/40 bg-[#F39924]/15 text-[#F39924]"
                        : isDark
                          ? "border-white/12 bg-white/[0.05] text-[#F39924]"
                          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#133B5D]"
                    }`}
                  >
                    <Icon className="h-4.5 w-4.5" aria-hidden="true" />
                  </span>
                  <span className="mt-3 font-display text-xs font-semibold leading-snug sm:text-[13px]">
                    {domain.label}
                  </span>
                </button>
              );
            })}
          </div>

          {/* Synchronized Domain Scope Callout */}
          <div
            id="domain-summary-panel"
            role="tabpanel"
            aria-labelledby={`domain-tab-${activeDomain.id}`}
            className={`mt-4 rounded-xl border p-4 sm:px-5 ${
              isDark
                ? "border-white/12 bg-[#0F2E49]/70 text-slate-200"
                : "border-[#E2E8F0] bg-white text-[#0F172A]"
            }`}
          >
            <AnimatePresence mode="wait" initial={false}>
              <motion.div
                key={activeDomain.id}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 6 }}
                animate={{ opacity: 1, y: 0 }}
                exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, y: -6 }}
                transition={{ duration: shouldReduceMotion ? 0.01 : 0.2, ease: EASE }}
                className="flex flex-col justify-between gap-2 sm:flex-row sm:items-center"
              >
                <div>
                  <p className="font-display text-sm font-semibold">{activeDomain.label}</p>
                  <p
                    className={`mt-0.5 text-xs sm:text-sm ${
                      isDark ? "text-slate-300" : "text-[#475569]"
                    }`}
                  >
                    {activeDomain.summary}
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className="inline-flex min-h-[40px] shrink-0 cursor-pointer items-center gap-1.5 text-xs font-semibold text-[#F39924] hover:underline"
                >
                  <span>Scope a Cohort</span>
                  <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
                </button>
              </motion.div>
            </AnimatePresence>
          </div>
        </section>

        {/* Section 04 — Interactive Module-Wise Curriculum (Dark Navy Workspace) */}
        <section
          id="module-curriculum"
          aria-labelledby="curriculum-heading"
          className="bg-[#071A2B] py-12 text-white sm:py-16"
        >
          <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
              <div>
                <h2
                  id="curriculum-heading"
                  className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
                >
                  Module-Wise <span className="text-[#F39924]">Curriculum</span>
                </h2>
                <p className="mt-1.5 text-sm text-slate-300">
                  Sequenced learning from fundamentals to impact.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setIsEnquiryOpen(true)}
                className="inline-flex min-h-[44px] w-fit cursor-pointer items-center gap-2 rounded-full border border-white/20 bg-white/[0.06] px-5 py-2 text-xs font-semibold text-white transition-colors hover:border-[#F39924] hover:bg-white/[0.12]"
              >
                <span>Request Custom Syllabus</span>
                <ArrowRight className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
              </button>
            </div>

            {/* 4-Stage Interactive Progression */}
            <div
              role="tablist"
              aria-label="Curriculum stages"
              className="mt-8 grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-4"
            >
              {CURRICULUM_MODULES.map((mod, idx) => {
                const Icon = mod.icon;
                const isSelected = idx === selectedModuleIdx;
                return (
                  <button
                    key={mod.id}
                    ref={(el) => {
                      moduleRefs.current[idx] = el;
                    }}
                    id={`module-tab-${mod.id}`}
                    type="button"
                    role="tab"
                    aria-selected={isSelected}
                    aria-controls="module-detail-panel"
                    tabIndex={isSelected ? 0 : -1}
                    onClick={() => setSelectedModuleIdx(idx)}
                    onKeyDown={(e) =>
                      handleListKeyDown(
                        e,
                        idx,
                        CURRICULUM_MODULES.length,
                        setSelectedModuleIdx,
                        moduleRefs
                      )
                    }
                    className={`relative flex h-full cursor-pointer flex-col justify-between rounded-2xl border p-5 text-left transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                      isSelected
                        ? "border-[#F39924] bg-[#0F2E49] shadow-[0_14px_34px_-14px_rgba(243,153,36,0.4)]"
                        : "border-white/12 bg-[#0B2237] hover:border-white/30"
                    }`}
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2">
                        <span
                          className={`rounded-md px-2.5 py-1 font-mono text-[11px] font-semibold ${
                            isSelected
                              ? "bg-[#F39924] text-[#071A2B]"
                              : "bg-white/[0.08] text-[#F39924]"
                          }`}
                        >
                          {mod.step}
                        </span>
                        <Icon
                          className={`h-4.5 w-4.5 ${
                            isSelected ? "text-[#F39924]" : "text-slate-300"
                          }`}
                          aria-hidden="true"
                        />
                      </div>
                      <h3 className="mt-4 font-display text-base font-bold text-white">
                        {mod.title}
                      </h3>
                      <p className="mt-2 text-xs leading-relaxed text-slate-300">
                        {mod.detail}
                      </p>
                    </div>

                    {/* Clean Bottom Connector Progress Bar (never crosses text) */}
                    <div
                      aria-hidden="true"
                      className="mt-5 h-1 w-full overflow-hidden rounded-full bg-white/10"
                    >
                      <div
                        className={`h-full transition-all duration-300 ${
                          isSelected ? "w-full bg-[#F39924]" : "w-0 bg-transparent"
                        }`}
                      />
                    </div>
                  </button>
                );
              })}
            </div>

            <div
              id="module-detail-panel"
              role="tabpanel"
              aria-labelledby={`module-tab-${activeModule.id}`}
              className="mt-4 rounded-xl border border-white/12 bg-[#0F2E49]/70 px-5 py-4 text-xs text-slate-200 sm:text-sm"
            >
              <span className="font-mono font-semibold text-[#F39924]">
                Stage {activeModule.step} &middot; {activeModule.title}:
              </span>{" "}
              {activeModule.detail}
            </div>
          </div>
        </section>

        {/* Section 05 — Our Training Methodology (Editorial Split) */}
        <section
          aria-labelledby="methodology-heading"
          className="mx-auto max-w-[1400px] px-4 py-12 sm:px-6 sm:py-16 lg:px-8"
        >
          <div className="grid items-center gap-8 lg:grid-cols-12 lg:gap-12">
            <motion.div {...revealProps(0)} className="lg:col-span-5">
              <h2
                id="methodology-heading"
                className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
              >
                Our Training{" "}
                <span className={isDark ? "text-[#F39924]" : "text-[#B6630F]"}>
                  Methodology
                </span>
              </h2>
              <p
                className={`mt-2 text-sm leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                A blended approach focused on practical outcomes, daily checkpoints, and
                stack-aligned engineering practice.
              </p>

              <div className="mt-6 overflow-hidden rounded-2xl border border-[#E2E8F0]/20 shadow-md">
                <img
                  src="/assets/corporate/corp-methodology.jpg"
                  alt="Corporate engineering team collaborating over a laptop"
                  width={900}
                  height={506}
                  loading="lazy"
                  className="aspect-[16/10] w-full object-cover"
                />
              </div>
            </motion.div>

            <div className="grid gap-4 sm:grid-cols-2 lg:col-span-7">
              {METHODOLOGY_ITEMS.map((item, idx) => {
                const Icon = item.icon;
                return (
                  <motion.div
                    key={item.title}
                    {...revealProps(idx * 0.06)}
                    className={`rounded-2xl border p-5 ${
                      isDark
                        ? "border-white/12 bg-[#0F2E49]"
                        : "border-[#E2E8F0] bg-white shadow-sm"
                    }`}
                  >
                    <span
                      className={`flex h-10 w-10 items-center justify-center rounded-xl ${
                        isDark
                          ? "bg-[#F39924]/15 text-[#F39924]"
                          : "bg-[#133B5D]/8 text-[#133B5D]"
                      }`}
                    >
                      <Icon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <h3 className="mt-4 font-display text-base font-semibold">
                      {item.title}
                    </h3>
                    <p
                      className={`mt-1.5 text-xs leading-relaxed sm:text-sm ${
                        isDark ? "text-slate-300" : "text-[#475569]"
                      }`}
                    >
                      {item.text}
                    </p>
                  </motion.div>
                );
              })}
            </div>
          </div>
        </section>

        {/* Section 06 — Interactive Modes of Delivery */}
        <section
          aria-labelledby="delivery-modes-heading"
          className="bg-[#071A2B] py-10 text-white sm:py-12"
        >
          <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="grid items-center gap-6 lg:grid-cols-12">
              <div className="lg:col-span-4">
                <h2
                  id="delivery-modes-heading"
                  className="font-display text-2xl font-bold tracking-tight"
                >
                  Modes of <span className="text-[#F39924]">Delivery</span>
                </h2>
                <p className="mt-1.5 text-sm text-slate-300">
                  Flexible training options tailored to your team&apos;s schedule and location.
                </p>
              </div>

              <div
                role="tablist"
                aria-label="Delivery modes"
                className="grid grid-cols-1 gap-3 sm:grid-cols-3 lg:col-span-8"
              >
                {DELIVERY_MODES.map((mode, idx) => {
                  const Icon = mode.icon;
                  const isSelected = idx === selectedModeIdx;
                  return (
                    <button
                      key={mode.id}
                      ref={(el) => {
                        modeRefs.current[idx] = el;
                      }}
                      id={`delivery-tab-${mode.id}`}
                      type="button"
                      role="tab"
                      aria-selected={isSelected}
                      aria-controls="delivery-detail-panel"
                      tabIndex={isSelected ? 0 : -1}
                      onClick={() => setSelectedModeIdx(idx)}
                      onKeyDown={(e) =>
                        handleListKeyDown(
                          e,
                          idx,
                          DELIVERY_MODES.length,
                          setSelectedModeIdx,
                          modeRefs
                        )
                      }
                      className={`relative flex min-h-[84px] cursor-pointer flex-col justify-between rounded-xl border p-4 text-left transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        isSelected
                          ? "border-[#F39924] bg-[#0F2E49]"
                          : "border-white/12 bg-[#0B2237] hover:border-white/30"
                      }`}
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="flex items-center gap-2 font-display text-sm font-semibold text-white">
                          <Icon className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                          {mode.title}
                        </span>
                        <span
                          aria-hidden="true"
                          className={`h-2.5 w-2.5 rounded-full ${
                            isSelected ? "bg-[#F39924]" : "bg-white/25"
                          }`}
                        />
                      </div>
                      <p className="mt-2 text-xs text-slate-300">{mode.summary}</p>
                    </button>
                  );
                })}
              </div>
            </div>

            <div
              id="delivery-detail-panel"
              role="tabpanel"
              aria-labelledby={`delivery-tab-${activeMode.id}`}
              className="mt-4 rounded-xl border border-white/12 bg-[#0F2E49]/75 px-5 py-3.5 text-xs text-slate-200 sm:text-sm"
            >
              <span className="font-semibold text-[#F39924]">{activeMode.title}:</span>{" "}
              {activeMode.detail}
            </div>
          </div>
        </section>

        {/* Section 07 — Lab Requirements, Assessment & Why KINI */}
        <section
          aria-label="Training requirements and evaluation"
          className="mx-auto max-w-[1400px] px-4 py-12 sm:px-6 sm:py-16 lg:px-8"
        >
          <div className="grid gap-6 md:grid-cols-3">
            {/* Lab Requirements */}
            <motion.div
              {...revealProps(0)}
              className={`rounded-2xl border p-6 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 className="font-display text-base font-bold">Lab Requirements</h2>
              <ul className="mt-4 space-y-2.5">
                {LAB_REQUIREMENTS.map((point) => (
                  <li
                    key={point}
                    className={`flex items-start gap-2.5 text-xs leading-relaxed sm:text-sm ${
                      isDark ? "text-slate-300" : "text-[#475569]"
                    }`}
                  >
                    <CheckCircle2
                      className="mt-0.5 h-4 w-4 shrink-0 text-[#F39924]"
                      aria-hidden="true"
                    />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            {/* Assessment & Evaluation */}
            <motion.div
              {...revealProps(0.08)}
              className={`rounded-2xl border p-6 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 className="font-display text-base font-bold">Assessment &amp; Evaluation</h2>
              <ul className="mt-4 space-y-2.5">
                {ASSESSMENT_ITEMS.map((point) => (
                  <li
                    key={point}
                    className={`flex items-start gap-2.5 text-xs leading-relaxed sm:text-sm ${
                      isDark ? "text-slate-300" : "text-[#475569]"
                    }`}
                  >
                    <CheckCircle2
                      className="mt-0.5 h-4 w-4 shrink-0 text-[#F39924]"
                      aria-hidden="true"
                    />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </motion.div>

            {/* Why KITS? / Why KINI? */}
            <motion.div
              {...revealProps(0.16)}
              className={`rounded-2xl border p-6 ${
                isDark
                  ? "border-white/12 bg-[#0F2E49]"
                  : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <h2 className="font-display text-base font-bold">Why KINI?</h2>
              <ul className="mt-4 space-y-2.5">
                {WHY_KITS.map((item) => {
                  const Icon = item.icon;
                  return (
                    <li
                      key={item.text}
                      className={`flex items-center gap-2.5 text-xs font-medium sm:text-sm ${
                        isDark ? "text-slate-200" : "text-[#0F172A]"
                      }`}
                    >
                      <Icon
                        className="h-4 w-4 shrink-0 text-[#F39924]"
                        aria-hidden="true"
                      />
                      <span>{item.text}</span>
                    </li>
                  );
                })}
              </ul>
            </motion.div>
          </div>
        </section>

        {/* Section 08 — Enterprise Benefits Strip */}
        <section
          aria-label="Enterprise program commitments"
          className="border-y border-white/10 bg-[#0B2237] py-6 text-white"
        >
          <div className="mx-auto grid max-w-[1400px] grid-cols-2 gap-4 px-4 sm:grid-cols-3 sm:px-6 lg:grid-cols-5 lg:px-8">
            {TRUST_BAR.map((item) => {
              const Icon = item.icon;
              return (
                <div key={item.label} className="flex items-center gap-2.5 text-xs font-medium text-slate-200">
                  <Icon className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                  <span>{item.label}</span>
                </div>
              );
            })}
          </div>
        </section>

        {/* Section 09 — Compact Cinematic Final CTA */}
        <section
          aria-labelledby="corp-cta-heading"
          className="mx-auto max-w-[1400px] px-4 py-12 pb-16 sm:px-6 lg:px-8"
        >
          <div className="relative overflow-hidden rounded-2xl bg-[#071A2B] px-6 py-10 text-white shadow-xl sm:px-10 sm:py-12">
            <div aria-hidden="true" className="pointer-events-none absolute inset-0">
              <img
                src="/assets/corporate/corp-cta.jpg"
                alt=""
                width={1400}
                height={500}
                loading="lazy"
                className="h-full w-full object-cover opacity-35"
              />
              <div
                className="absolute inset-0"
                style={{
                  background:
                    "linear-gradient(95deg, rgba(7, 26, 43, 0.96) 0%, rgba(7, 26, 43, 0.84) 55%, rgba(7, 26, 43, 0.65) 100%)",
                }}
              />
            </div>

            <div className="relative z-10 flex flex-col items-start justify-between gap-6 lg:flex-row lg:items-center">
              <div className="max-w-xl">
                <h2
                  id="corp-cta-heading"
                  className="font-display text-2xl font-bold tracking-tight sm:text-3xl"
                >
                  Upskill your team.{" "}
                  <span className="text-[#F39924]">Deliver real impact.</span>
                </h2>
                <p className="mt-2 text-sm leading-relaxed text-slate-200">
                  Let&apos;s design a cohort program that fits your engineering goals, stack, and
                  delivery timeline.
                </p>
              </div>

              <div className="flex flex-wrap items-center gap-3">
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className="inline-flex min-h-[46px] cursor-pointer items-center gap-2 rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Enquire for Corporate Training</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>

                <Link
                  to="/contact"
                  className="inline-flex min-h-[46px] items-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-5 py-3 text-sm font-semibold text-white transition-colors hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                >
                  <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                  <span>Contact Studio</span>
                </Link>
              </div>
            </div>
          </div>
        </section>
      </main>

      <Suspense fallback={null}>
        <Footer compact />
      </Suspense>

      {isEnquiryOpen && (
        <Suspense fallback={null}>
          <EnquiryWidget isOpen={isEnquiryOpen} onClose={() => setIsEnquiryOpen(false)} />
        </Suspense>
      )}
    </div>
  );
}
