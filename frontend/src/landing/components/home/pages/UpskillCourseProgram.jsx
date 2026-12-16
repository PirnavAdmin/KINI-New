import { Suspense, lazy, useRef, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  ArrowRight,
  Award,
  BookOpen,
  Briefcase,
  CheckCircle2,
  ChevronDown,
  Code2,
  Compass,
  Gamepad2,
  Layers,
  Megaphone,
  MessageCircle,
  Palette,
  Rocket,
  ShieldCheck,
  Star,
  TrendingUp,
  Users,
  Video,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { useEnrollment } from "@landing-shared/context/ModalProvider";
import PublicCourseCatalog from "../components/FeaturedCourses";

const CareerRoadmapGenerator = lazy(() => import("../components/Careerroadmapgenerator"));
const Footer = lazy(() => import("@landing-shared/components/Footer"));

const EASE = [0.22, 1, 0.36, 1];

const TRACK_DOMAINS = [
  { id: "business", label: "Business", icon: Briefcase },
  { id: "development", label: "Development", icon: Code2 },
  { id: "design", label: "Design", icon: Palette },
  { id: "language", label: "Language", icon: BookOpen },
  { id: "marketing", label: "Marketing", icon: Megaphone },
  { id: "finance", label: "Finance", icon: TrendingUp },
];

const HERO_BENEFITS = [
  {
    icon: Award,
    title: "Corporate Level Training",
    desc: "Industry-relevant curriculum built by working practitioners",
  },
  {
    icon: Briefcase,
    title: "Guaranteed Internship",
    desc: "Real-world experience with hiring partner teams",
  },
  {
    icon: ShieldCheck,
    title: "100% Placement Assistance",
    desc: "Dedicated career support, mock interviews, and referrals",
  },
];

const INTERNSHIP_PILLARS = [
  {
    id: "training",
    num: "01",
    icon: Award,
    title: "Corporate Level Training",
    desc: "Get guaranteed internship and 100% placement assistance with our industry-aligned training programs.",
    nodeLabel: "Curriculum Alignment",
  },
  {
    id: "real-work",
    num: "02",
    icon: Briefcase,
    title: "Real companies, real work",
    desc: "Partner companies give you actual projects, not busy work.",
    nodeLabel: "Partner Briefs",
  },
  {
    id: "early-start",
    num: "03",
    icon: Rocket,
    title: "Starts before you graduate",
    desc: "Begin your internship while still completing your track.",
    nodeLabel: "In-Track Onboarding",
  },
  {
    id: "placement-team",
    num: "04",
    icon: Users,
    title: "Dedicated placement team",
    desc: "Our placement team prepares your resume, mock interviews, and referrals.",
    nodeLabel: "Career Support",
  },
];

const FEATURES = [
  {
    num: "01",
    icon: Code2,
    title: "Hands-On Learning",
    desc: "Learn by building, practicing, and applying skills to real scenarios.",
    span: "lg:col-span-7",
  },
  {
    num: "02",
    icon: Users,
    title: "Expert Mentors",
    desc: "Learn directly from industry leaders with real-world experience.",
    span: "lg:col-span-5",
  },
  {
    num: "03",
    icon: Video,
    title: "Live Classes",
    desc: "Interactive sessions with instructors in real-time to clear your doubts instantly.",
    span: "lg:col-span-5",
  },
  {
    num: "04",
    icon: Gamepad2,
    title: "Fun & Interactive",
    desc: "Gamified learning paths keep you motivated and engaged every step.",
    span: "lg:col-span-7",
  },
];

// Preserved from original UpskillCourseProgram.jsx; "Learner" entry flagged for business-team confirmation.
const INSTRUCTORS = [
  {
    name: "Learner",
    role: "Lead Mentor",
    bio: "10+ years in product and tech. Previously at major startups. Teaches practical skills, not theory.",
    initials: "SS",
  },
  {
    name: "Sneha Reddy",
    role: "Design & UX Lead",
    bio: "Ex-senior designer with work at top product companies. Mentors students on building real portfolios.",
    initials: "SR",
  },
  {
    name: "Poorna Sai",
    role: "Full-Stack Engineering",
    bio: "Built and shipped products used by thousands. Passionate about teaching clean, production-ready code.",
    initials: "PS",
  },
];

const QUOTES = [
  {
    name: "Priya",
    role: "UX Designer — Batch 1 preview student",
    text: "The mentor feedback loop is what made it stick. I shipped a real portfolio piece in week 3, not week 12.",
    initials: "PN",
  },
  {
    name: "Lahari Lakshmi",
    role: "Full-Stack Developer — Beta cohort",
    text: "I compared four platforms before this one. This was the only one that felt built for finishing, not just starting.",
    initials: "LL",
  },
  {
    name: "M. Narayana",
    role: "Marketing Lead — Early access",
    text: "The live sessions mean you actually stay on track. I finished the whole track in 6 weeks.",
    initials: "MN",
  },
];

const FAQS = [
  {
    q: "Is this suitable for complete beginners?",
    a: "Absolutely. Our tracks start from the ground up. No prior experience needed — just a willingness to put in the work.",
  },
  {
    q: "Are classes live or pre-recorded?",
    a: "Both. You get live weekly sessions with your mentor, plus recorded modules you can revisit anytime at your own pace.",
  },
  {
    q: "How does the guaranteed internship work?",
    a: "Once you complete 80% of your track, our placement team connects you with hiring partners. We help you apply, prep for interviews, and land a paid internship — before you graduate.",
  },
  {
    q: "Can I study while working full-time?",
    a: "Yes. Live sessions are scheduled on weekends, and all content is available on-demand. Most working students invest 8–10 hours per week.",
  },
  {
    q: "What if I fall behind?",
    a: "No worries. You keep lifetime access to all content and can join the next cohort's live sessions for free if you need more time.",
  },
];

const LEARNING_PLAN_MILESTONES = [
  { step: "01", label: "Cohort Onboarding", icon: Compass },
  { step: "02", label: "Live Mentor Sessions", icon: Video },
  { step: "03", label: "Portfolio Projects", icon: Layers },
  { step: "04", label: "Internship & Placement Support", icon: Briefcase },
];

function scrollToExplorer(e, reduceMotion) {
  e.preventDefault();
  const target = document.getElementById("programs-explorer");
  if (!target) return;
  target.scrollIntoView({ behavior: reduceMotion ? "auto" : "smooth", block: "start" });
}

function HeroSection({ onOpenModal, reduceMotion }) {
  const [activeTrackIdx, setActiveTrackIdx] = useState(0);
  const tabRefs = useRef([]);
  const activeTrack = TRACK_DOMAINS[activeTrackIdx];
  const ActiveTrackIcon = activeTrack.icon;

  const handleTrackKeyDown = (e, idx) => {
    let next = null;
    if (e.key === "ArrowRight" || e.key === "ArrowDown") {
      next = (idx + 1) % TRACK_DOMAINS.length;
    } else if (e.key === "ArrowLeft" || e.key === "ArrowUp") {
      next = (idx - 1 + TRACK_DOMAINS.length) % TRACK_DOMAINS.length;
    } else if (e.key === "Home") {
      next = 0;
    } else if (e.key === "End") {
      next = TRACK_DOMAINS.length - 1;
    }
    if (next !== null) {
      e.preventDefault();
      setActiveTrackIdx(next);
      tabRefs.current[next]?.focus();
    }
  };

  return (
    <section
      aria-labelledby="programs-hero-heading"
      className="relative overflow-x-clip bg-[#071A2B] py-10 text-white sm:py-16 lg:py-20"
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="grid items-center gap-10 lg:grid-cols-12 lg:gap-12">
          {/* Left: Editorial Copy + Primary Actions */}
          <div className="lg:col-span-6">
            <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
              KINI Programs &middot; Limited Seats Available
            </p>
            <h1
              id="programs-hero-heading"
              className="mt-3 max-w-2xl font-display text-[2rem] font-bold leading-[1.08] tracking-tight text-white sm:text-5xl lg:text-[3.35rem]"
              style={{ textWrap: "balance" }}
            >
              Learn skills that{" "}
              <span className="text-[#F39924]">actually compound.</span>
            </h1>
            <p
              className="mt-4 max-w-xl text-sm leading-relaxed text-slate-300 sm:text-base"
              style={{ textWrap: "pretty" }}
            >
              Structured tracks across Business, Development, Design, Language, Marketing, and
              Finance — built for students, career switchers, and working professionals who want
              live mentor sessions, real portfolio projects, and dedicated placement support.
            </p>

            <div className="mt-6 flex flex-col gap-3 sm:mt-8 sm:flex-row sm:items-center">
              <a
                href="#programs-explorer"
                onClick={(e) => scrollToExplorer(e, reduceMotion)}
                className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] transition-colors duration-200 hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] focus-visible:ring-offset-2 focus-visible:ring-offset-[#071A2B]"
              >
                <span>Browse Live Programs</span>
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </a>
              <button
                type="button"
                onClick={(e) => onOpenModal(null, e.currentTarget)}
                className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.04] px-7 py-3 text-sm font-semibold text-white transition-colors duration-200 hover:border-white/45 hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] focus-visible:ring-offset-2 focus-visible:ring-offset-[#071A2B]"
              >
                <span>Apply for New Batch</span>
              </button>
            </div>
          </div>

          {/* Right: Interactive Track & Outcome Explorer */}
          <div className="lg:col-span-6">
            <div className="rounded-3xl border border-white/12 bg-[#0F2E49] p-5 shadow-2xl sm:p-7">
              <div className="flex flex-wrap items-center justify-between gap-2 border-b border-white/10 pb-3.5">
                <span className="font-mono text-[11px] font-semibold uppercase tracking-[0.16em] text-[#F39924]">
                  Track &amp; Outcome Explorer
                </span>
                <span className="font-mono text-[11px] text-slate-300">
                  Every Skill Level Welcome
                </span>
              </div>

              {/* Six Existing Track Domains (Keyboard Accessible Tablist) */}
              <div
                role="tablist"
                aria-label="Explore KINI track domains"
                className="mt-4 flex flex-wrap gap-2"
              >
                {TRACK_DOMAINS.map((track, idx) => {
                  const Icon = track.icon;
                  const isSelected = idx === activeTrackIdx;
                  return (
                    <button
                      key={track.id}
                      ref={(el) => {
                        tabRefs.current[idx] = el;
                      }}
                      id={`programs-track-tab-${track.id}`}
                      type="button"
                      role="tab"
                      aria-selected={isSelected}
                      aria-controls="programs-track-panel"
                      tabIndex={isSelected ? 0 : -1}
                      onClick={() => setActiveTrackIdx(idx)}
                      onKeyDown={(e) => handleTrackKeyDown(e, idx)}
                      className={`relative inline-flex min-h-[44px] items-center gap-1.5 rounded-xl border px-3.5 py-2 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        isSelected
                          ? "border-[#F39924] text-[#071A2B]"
                          : "border-white/10 bg-[#071A2B]/65 text-slate-200 hover:border-white/30 hover:text-white"
                      }`}
                    >
                      {isSelected && (
                        <motion.span
                          layoutId={reduceMotion ? undefined : "programs-hero-track-pill"}
                          transition={{ type: "spring", stiffness: 360, damping: 30 }}
                          className="absolute inset-0 rounded-[10px] bg-[#F39924]"
                          aria-hidden="true"
                        />
                      )}
                      <Icon className="relative z-10 h-3.5 w-3.5 shrink-0" aria-hidden="true" />
                      <span className="relative z-10">{track.label}</span>
                    </button>
                  );
                })}
              </div>

              {/* Synchronized Educational Flow Visualization + Core Outcomes */}
              <motion.div
                key={activeTrack.id}
                id="programs-track-panel"
                role="tabpanel"
                aria-labelledby={`programs-track-tab-${activeTrack.id}`}
                initial={reduceMotion ? false : { opacity: 0, y: 6 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.2, ease: EASE }}
                className="mt-5 rounded-2xl border border-white/10 bg-[#071A2B]/80 p-4 sm:p-5"
              >
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-2.5">
                    <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-[#F39924] text-[#071A2B]">
                      <ActiveTrackIcon className="h-4 w-4" aria-hidden="true" />
                    </span>
                    <div>
                      <p className="font-display text-sm font-bold text-white sm:text-base">
                        {activeTrack.label} Track Structure
                      </p>
                      <p className="font-mono text-[11px] text-slate-400">
                        Live Mentor Sessions &middot; Portfolio Projects
                      </p>
                    </div>
                  </div>
                </div>

                {/* Lightweight SVG Learning Flow */}
                <svg
                  viewBox="0 0 420 56"
                  fill="none"
                  className="mt-4 w-full"
                  aria-hidden="true"
                >
                  <line
                    x1="56"
                    y1="28"
                    x2="364"
                    y2="28"
                    stroke="rgba(255,255,255,0.16)"
                    strokeWidth="2"
                  />
                  <motion.line
                    x1="56"
                    y1="28"
                    x2="364"
                    y2="28"
                    stroke="#F39924"
                    strokeWidth="2"
                    strokeDasharray="4 4"
                    initial={reduceMotion ? false : { pathLength: 0 }}
                    animate={{ pathLength: 1 }}
                    transition={{ duration: 0.6, ease: EASE }}
                  />
                  <rect x="8" y="12" width="112" height="32" rx="8" fill="#0F2E49" stroke="#F39924" strokeWidth="1.2" />
                  <text x="64" y="32" textAnchor="middle" fill="#FFFFFF" fontSize="10" fontWeight="600">
                    Live Sessions
                  </text>

                  <rect x="154" y="12" width="112" height="32" rx="8" fill="#0F2E49" stroke="rgba(255,255,255,0.2)" strokeWidth="1.2" />
                  <text x="210" y="32" textAnchor="middle" fill="#FFFFFF" fontSize="10" fontWeight="600">
                    Real Projects
                  </text>

                  <rect x="300" y="12" width="112" height="32" rx="8" fill="#F39924" />
                  <text x="356" y="32" textAnchor="middle" fill="#071A2B" fontSize="10" fontWeight="700">
                    Career Support
                  </text>
                </svg>

                {/* Preserved 3 Core Outcomes */}
                <ul className="mt-4 divide-y divide-white/10 border-t border-white/10 pt-3">
                  {HERO_BENEFITS.map((item, idx) => (
                    <li
                      key={item.title}
                      className={`flex items-start gap-3 ${
                        idx === 0 ? "pb-2.5" : idx === HERO_BENEFITS.length - 1 ? "pt-2.5" : "py-2.5"
                      }`}
                    >
                      <span className="mt-0.5 flex h-7 w-7 shrink-0 items-center justify-center rounded-lg bg-[#0F2E49] text-[#F39924]">
                        <item.icon className="h-3.5 w-3.5" aria-hidden="true" />
                      </span>
                      <div className="min-w-0">
                        <p className="font-display text-xs font-semibold text-white sm:text-sm">
                          {item.title}
                        </p>
                        <p className="text-xs leading-relaxed text-slate-300">{item.desc}</p>
                      </div>
                    </li>
                  ))}
                </ul>
              </motion.div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

function InternshipSection({ onOpenModal, reduceMotion }) {
  const [activeIdx, setActiveIdx] = useState(0);
  const activeItem = INTERNSHIP_PILLARS[activeIdx];
  const ActiveIcon = activeItem.icon;

  return (
    <section
      id="internship-support"
      aria-labelledby="internship-heading"
      className="bg-[#071A2B] py-16 text-white sm:py-20"
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="grid items-start gap-10 lg:grid-cols-12 lg:gap-12">
          {/* Left: Core Promise + Active Visual Node */}
          <div className="lg:col-span-5">
            <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
              Our Core Promise
            </p>
            <h2
              id="internship-heading"
              className="mt-3 font-display text-3xl font-bold leading-tight tracking-tight text-white sm:text-4xl"
              style={{ textWrap: "balance" }}
            >
              Every learner gets a real internship. Guaranteed.
            </h2>
            <p
              className="mt-4 text-base leading-relaxed text-slate-300"
              style={{ textWrap: "pretty" }}
            >
              We don&apos;t just hand you a certificate. Before you graduate, we place you in a
              paid internship with one of our hiring partners — hands-on experience that shows on
              your resume.
            </p>

            {/* Animated Beam Highlight Card */}
            <div className="mt-6 rounded-2xl border border-white/10 bg-[#0F2E49] p-5">
              <div className="flex items-center justify-between gap-2">
                <span className="font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
                  Connected Benefit {activeItem.num}
                </span>
                <span className="font-mono text-[11px] text-slate-300">
                  {activeItem.nodeLabel}
                </span>
              </div>

              <svg viewBox="0 0 320 44" fill="none" className="mt-3 w-full" aria-hidden="true">
                <line x1="28" y1="22" x2="292" y2="22" stroke="rgba(255,255,255,0.12)" strokeWidth="2" />
                <motion.line
                  key={activeItem.id}
                  x1="28"
                  y1="22"
                  x2="292"
                  y2="22"
                  stroke="#F39924"
                  strokeWidth="2.5"
                  strokeLinecap="round"
                  initial={reduceMotion ? false : { pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.55, ease: EASE }}
                />
                <circle cx="28" cy="22" r="5" fill="#133B5D" stroke="#F39924" strokeWidth="2" />
                <circle cx="292" cy="22" r="5" fill="#F39924" />
              </svg>

              <div className="mt-2 flex items-start gap-3">
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[#F39924] text-[#071A2B]">
                  <ActiveIcon className="h-5 w-5" aria-hidden="true" />
                </span>
                <div>
                  <h3 className="font-display text-base font-bold text-white">
                    {activeItem.title}
                  </h3>
                  <p className="mt-1 text-xs leading-relaxed text-slate-300">{activeItem.desc}</p>
                </div>
              </div>
            </div>

            <button
              type="button"
              onClick={(e) => onOpenModal(null, e.currentTarget)}
              className="mt-7 inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] transition-colors duration-200 hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] focus-visible:ring-offset-2 focus-visible:ring-offset-[#071A2B]"
            >
              <span>Claim Your Seat</span>
              <ArrowRight className="h-4 w-4" aria-hidden="true" />
            </button>
          </div>

          {/* Right: Connected 4-Benefit Grid with Balanced Heights */}
          <div className="grid gap-4 sm:grid-cols-2 lg:col-span-7">
            {INTERNSHIP_PILLARS.map((item, idx) => {
              const Icon = item.icon;
              const isActive = idx === activeIdx;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setActiveIdx(idx)}
                  onMouseEnter={() => setActiveIdx(idx)}
                  aria-pressed={isActive}
                  className={`flex h-full min-h-[44px] flex-col justify-between rounded-2xl border p-6 text-left transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                    isActive
                      ? "border-[#F39924]/70 bg-[#0F2E49] shadow-[0_14px_34px_rgba(0,0,0,0.28)]"
                      : "border-white/10 bg-[#0F2E49]/60 hover:border-white/25"
                  }`}
                >
                  <div>
                    <div className="flex items-center justify-between gap-2">
                      <span
                        className={`flex h-10 w-10 items-center justify-center rounded-xl transition-colors ${
                          isActive
                            ? "bg-[#F39924] text-[#071A2B]"
                            : "bg-[#071A2B] text-[#F39924] ring-1 ring-white/10"
                        }`}
                      >
                        <Icon className="h-5 w-5" aria-hidden="true" />
                      </span>
                      <span className="font-mono text-xs text-slate-400">{item.num}</span>
                    </div>
                    <h3 className="mt-4 font-display text-base font-semibold text-white">
                      {item.title}
                    </h3>
                    <p className="mt-2 text-sm leading-relaxed text-slate-300">{item.desc}</p>
                  </div>
                  <p className="mt-4 border-t border-white/10 pt-3 font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
                    {item.nodeLabel}
                  </p>
                </button>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}

function FeatureMicroVisual({ num, isDark, reduceMotion }) {
  const surface = isDark ? "border-white/10 bg-[#071A2B]/70" : "border-[#E2E8F0] bg-[#FAF9F6]";
  if (num === "01") {
    return (
      <div className={`mt-5 flex flex-wrap items-center gap-2 rounded-xl border p-3 ${surface}`}>
        {["Concept", "Build", "Feedback", "Ship"].map((step, i) => (
          <span
            key={step}
            className={`rounded-lg px-2.5 py-1 font-mono text-[11px] font-semibold ${
              i === 1
                ? "bg-[#F39924] text-[#071A2B]"
                : isDark
                  ? "bg-white/10 text-slate-200"
                  : "bg-white text-[#0F172A] border border-[#E2E8F0]"
            }`}
          >
            {step}
          </span>
        ))}
      </div>
    );
  }
  if (num === "02") {
    return (
      <div className={`mt-5 flex items-center justify-between rounded-xl border px-3.5 py-2.5 ${surface}`}>
        <span className="text-xs font-medium">Practitioner Mentor</span>
        <span className="font-mono text-[11px] font-semibold text-[#F39924]">1:1 Guidance</span>
      </div>
    );
  }
  if (num === "03") {
    return (
      <div className={`mt-5 flex items-center justify-between rounded-xl border px-3.5 py-2.5 ${surface}`}>
        <span className="inline-flex items-center gap-2 text-xs font-medium">
          <span
            className={`h-2 w-2 rounded-full bg-[#F39924] ${reduceMotion ? "" : "animate-pulse"}`}
            aria-hidden="true"
          />
          Real-Time Q&amp;A
        </span>
        <span className="font-mono text-[11px] text-slate-400">Live</span>
      </div>
    );
  }
  return (
    <div className={`mt-5 rounded-xl border p-3 ${surface}`}>
      <div className="flex items-center justify-between text-xs font-medium">
        <span>Milestone Progression</span>
        <span className="font-mono text-[11px] text-[#F39924]">Track Mastery</span>
      </div>
      <div className={`mt-2 h-1.5 w-full overflow-hidden rounded-full ${isDark ? "bg-white/10" : "bg-[#E2E8F0]"}`}>
        <div className="h-full w-3/4 rounded-full bg-[#F39924]" />
      </div>
    </div>
  );
}

function WhyKiniSection({ isDark, reduceMotion }) {
  return (
    <section
      id="why"
      aria-labelledby="why-kini-heading"
      className={`py-16 transition-colors sm:py-20 ${
        isDark ? "bg-[#0F2E49] text-white" : "bg-white text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
          <div className="max-w-2xl">
            <p
              className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Why choose Kini Edx Hub
            </p>
            <h2
              id="why-kini-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
              style={{ textWrap: "balance" }}
            >
              More than a course library
            </h2>
          </div>
          <p
            className={`max-w-md text-sm leading-relaxed ${
              isDark ? "text-slate-300" : "text-[#475569]"
            }`}
          >
            We make learning joyful, accessible, and effective — with a platform built around
            actually finishing what you start.
          </p>
        </div>

        {/* Asymmetric Editorial Bento Grid */}
        <div className="mt-10 grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-12">
          {FEATURES.map((f, idx) => (
            <motion.article
              key={f.title}
              initial={reduceMotion ? false : { opacity: 0, y: 14 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true, amount: 0.2 }}
              transition={{ duration: 0.42, delay: reduceMotion ? 0 : idx * 0.06, ease: EASE }}
              className={`flex flex-col justify-between rounded-2xl border p-6 transition-colors duration-200 sm:p-7 ${f.span} ${
                isDark
                  ? "border-white/10 bg-[#071A2B]/80 hover:border-white/25"
                  : "border-[#E2E8F0] bg-[#FAF9F6] hover:border-[#133B5D]/35"
              }`}
            >
              <div>
                <div className="flex items-center justify-between">
                  <span
                    className={`font-mono text-xs font-semibold ${
                      isDark ? "text-[#F39924]" : "text-[#B6630F]"
                    }`}
                  >
                    {f.num}
                  </span>
                  <span
                    className={`flex h-9 w-9 items-center justify-center rounded-lg ${
                      isDark ? "bg-white/10 text-[#F39924]" : "bg-white text-[#133B5D] border border-[#E2E8F0]"
                    }`}
                  >
                    <f.icon className="h-4 w-4" aria-hidden="true" />
                  </span>
                </div>
                <h3 className="mt-4 font-display text-xl font-bold">{f.title}</h3>
                <p
                  className={`mt-2 text-sm leading-relaxed ${
                    isDark ? "text-slate-300" : "text-[#475569]"
                  }`}
                >
                  {f.desc}
                </p>
              </div>
              <FeatureMicroVisual num={f.num} isDark={isDark} reduceMotion={reduceMotion} />
            </motion.article>
          ))}
        </div>
      </div>
    </section>
  );
}

function MentorsAndStoriesSection() {
  const [selectedStoryIdx, setSelectedStoryIdx] = useState(0);

  return (
    <section
      id="mentors-stories"
      aria-labelledby="mentors-heading"
      className="bg-[#071A2B] py-16 text-white sm:py-20"
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="max-w-2xl">
          <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
            Your Mentors
          </p>
          <h2
            id="mentors-heading"
            className="mt-3 font-display text-3xl font-bold tracking-tight text-white sm:text-4xl"
            style={{ textWrap: "balance" }}
          >
            Learn from people who&apos;ve done it
          </h2>
          <p className="mt-3 text-base text-slate-300">
            Not just educators — practitioners who are active in their fields right now.
          </p>
        </div>

        {/* Tablet 2-col -> Desktop 3-col prevents narrow text compression */}
        <div className="mt-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {INSTRUCTORS.map((ins) => (
            <article
              key={`${ins.name}-${ins.initials}`}
              className="rounded-2xl border border-white/10 bg-[#0F2E49] p-6"
            >
              <div className="flex items-center gap-4">
                <span
                  aria-hidden="true"
                  className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-[#071A2B] font-mono text-sm font-bold text-[#F39924] ring-1 ring-white/10"
                >
                  {ins.initials}
                </span>
                <div>
                  <h3 className="font-display text-base font-semibold text-white">{ins.name}</h3>
                  <p className="font-mono text-xs text-[#F39924]">{ins.role}</p>
                </div>
              </div>
              <p className="mt-4 text-sm leading-relaxed text-slate-300">{ins.bio}</p>
            </article>
          ))}
        </div>

        {/* Student Stories (Semantic figcaption instead of footer inside blockquote) */}
        <div id="reviews" className="mt-16 border-t border-white/10 pt-14">
          <div className="flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
            <div className="max-w-2xl">
              <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
                From Early Learners
              </p>
              <h2
                className="mt-3 font-display text-2xl font-bold tracking-tight text-white sm:text-3xl"
                style={{ textWrap: "balance" }}
              >
                Learners who finished, not just started
              </h2>
            </div>

            <div className="flex flex-wrap gap-2" role="group" aria-label="Highlight learner story">
              {QUOTES.map((q, idx) => (
                <button
                  key={q.name}
                  type="button"
                  onClick={() => setSelectedStoryIdx(idx)}
                  aria-pressed={selectedStoryIdx === idx}
                  className={`min-h-[44px] rounded-full border px-4 py-1.5 text-xs font-semibold transition-colors ${
                    selectedStoryIdx === idx
                      ? "border-[#F39924] bg-[#F39924] text-[#071A2B]"
                      : "border-white/15 bg-white/5 text-slate-200 hover:border-white/30"
                  }`}
                >
                  {q.name}
                </button>
              ))}
            </div>
          </div>

          <div className="mt-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {QUOTES.map((q, idx) => {
              const isHighlighted = idx === selectedStoryIdx;
              return (
                <figure
                  key={q.name}
                  onMouseEnter={() => setSelectedStoryIdx(idx)}
                  className={`flex flex-col justify-between rounded-2xl border p-6 transition-all duration-200 ${
                    isHighlighted
                      ? "border-[#F39924]/70 bg-[#0F2E49] shadow-[0_14px_34px_rgba(0,0,0,0.28)]"
                      : "border-white/10 bg-[#0F2E49]/70"
                  }`}
                >
                  <div>
                    <div className="flex gap-1 text-[#F39924]" aria-label="5 out of 5 stars">
                      {Array.from({ length: 5 }).map((_, starIdx) => (
                        <Star key={starIdx} className="h-3.5 w-3.5 fill-current" aria-hidden="true" />
                      ))}
                    </div>
                    <blockquote className="mt-4 text-sm leading-relaxed text-slate-200">
                      &ldquo;{q.text}&rdquo;
                    </blockquote>
                  </div>
                  <figcaption className="mt-6 flex items-center gap-3 border-t border-white/10 pt-4">
                    <span
                      aria-hidden="true"
                      className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-[#071A2B] font-mono text-xs font-semibold text-[#F39924] ring-1 ring-white/10"
                    >
                      {q.initials}
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-white">{q.name}</p>
                      <p className="text-xs text-slate-400">{q.role}</p>
                    </div>
                  </figcaption>
                </figure>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}

function FAQSection({ isDark, reduceMotion }) {
  const [openIndex, setOpenIndex] = useState(0);

  return (
    <section
      id="faq"
      aria-labelledby="programs-faq-heading"
      className={`py-16 transition-colors sm:py-20 ${
        isDark ? "bg-[#0B2237] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="grid gap-10 lg:grid-cols-12">
          <div className="lg:col-span-4">
            <p
              className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Questions
            </p>
            <h2
              id="programs-faq-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
              style={{ textWrap: "balance" }}
            >
              Frequently asked
            </h2>
            <p
              className={`mt-3 text-sm leading-relaxed ${
                isDark ? "text-slate-300" : "text-[#475569]"
              }`}
            >
              Clear answers on batch schedules, mentorship, and internship placement.
            </p>
          </div>

          <div
            className={`divide-y border-y lg:col-span-8 ${
              isDark
                ? "divide-white/10 border-white/10"
                : "divide-[#E2E8F0] border-[#E2E8F0]"
            }`}
          >
            {FAQS.map((faq, idx) => {
              const isOpen = openIndex === idx;
              const panelId = `programs-faq-panel-${idx}`;
              return (
                <div key={faq.q}>
                  <button
                    type="button"
                    aria-expanded={isOpen}
                    aria-controls={panelId}
                    onClick={() => setOpenIndex(isOpen ? -1 : idx)}
                    className="flex min-h-[52px] w-full items-center justify-between gap-4 py-4 text-left focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                  >
                    <span className="font-display text-base font-semibold">{faq.q}</span>
                    <ChevronDown
                      className={`h-4 w-4 shrink-0 transition-transform duration-200 ${
                        isOpen ? "rotate-180 text-[#F39924]" : isDark ? "text-slate-400" : "text-[#475569]"
                      }`}
                      aria-hidden="true"
                    />
                  </button>
                  <AnimatePresence initial={false}>
                    {isOpen && (
                      <motion.div
                        id={panelId}
                        initial={reduceMotion ? false : { height: 0, opacity: 0 }}
                        animate={{ height: "auto", opacity: 1 }}
                        exit={reduceMotion ? undefined : { height: 0, opacity: 0 }}
                        transition={{ duration: 0.24, ease: EASE }}
                        className="overflow-hidden"
                      >
                        <p
                          className={`pb-5 pr-8 text-sm leading-relaxed ${
                            isDark ? "text-slate-300" : "text-[#475569]"
                          }`}
                        >
                          {faq.a}
                        </p>
                      </motion.div>
                    )}
                  </AnimatePresence>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}

function FinalCTASection({ isDark, onOpenModal, reduceMotion }) {
  return (
    <section
      aria-labelledby="programs-cta-heading"
      className={`border-t py-16 transition-colors sm:py-20 ${
        isDark ? "border-white/10 bg-[#071A2B]" : "border-[#E2E8F0] bg-white"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="rounded-3xl border border-white/10 bg-[#0F2E49] p-8 text-white shadow-[0_24px_64px_rgba(7,26,43,0.28)] sm:p-12 lg:p-14">
          <div className="grid items-center gap-10 lg:grid-cols-12">
            {/* Left: Conversion Headline & Actions */}
            <div className="lg:col-span-6">
              <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
                New Batch starts soon &middot; seats are limited
              </p>
              <h2
                id="programs-cta-heading"
                className="mt-4 font-display text-3xl font-bold tracking-tight text-white sm:text-4xl lg:text-[2.65rem] lg:leading-[1.12]"
                style={{ textWrap: "balance" }}
              >
                Your next skill is{" "}
                <span className="text-[#F39924]">one course away.</span>
              </h2>
              <p className="mt-4 max-w-md text-base leading-relaxed text-slate-300">
                Join our founding batch and build something real from day one. Guaranteed internship
                placement included.
              </p>

              <div className="mt-8 flex flex-col gap-3 sm:flex-row sm:items-center">
                <button
                  type="button"
                  onClick={(e) => onOpenModal(null, e.currentTarget)}
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] transition-colors duration-200 hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Apply for New Batch</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </button>
                <a
                  href="#programs-explorer"
                  onClick={(e) => scrollToExplorer(e, reduceMotion)}
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.04] px-7 py-3 text-sm font-semibold text-white transition-colors duration-200 hover:border-white/45 hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <span>Browse Courses</span>
                </a>
              </div>

              <p className="mt-6 text-sm text-slate-300">
                Have questions?{" "}
                <a
                  href="https://wa.me/919000198239"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex min-h-[44px] items-center gap-1.5 font-semibold text-[#F39924] underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                >
                  <MessageCircle className="h-4 w-4" aria-hidden="true" />
                  <span>Chat with us on WhatsApp</span>
                </a>
              </p>
            </div>

            {/* Right: Curriculum Milestone & Learning Plan Visual (unique to Programs) */}
            <div className="lg:col-span-6">
              <div className="rounded-2xl border border-white/10 bg-[#071A2B]/80 p-5 sm:p-6">
                <div className="flex items-center justify-between border-b border-white/10 pb-3">
                  <span className="font-mono text-xs font-semibold uppercase tracking-[0.16em] text-[#F39924]">
                    Curriculum Learning Plan
                  </span>
                  <span className="font-mono text-[11px] text-slate-300">4 Key Milestones</span>
                </div>

                <ul className="mt-4 space-y-3">
                  {LEARNING_PLAN_MILESTONES.map((item, idx) => {
                    const Icon = item.icon;
                    return (
                      <motion.li
                        key={item.step}
                        initial={reduceMotion ? false : { opacity: 0, x: 10 }}
                        whileInView={{ opacity: 1, x: 0 }}
                        viewport={{ once: true, amount: 0.2 }}
                        transition={{ duration: 0.35, delay: reduceMotion ? 0 : idx * 0.08, ease: EASE }}
                        className="flex items-center justify-between gap-3 rounded-xl border border-white/10 bg-[#0F2E49]/80 px-4 py-3"
                      >
                        <div className="flex items-center gap-3">
                          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#071A2B] text-[#F39924]">
                            <Icon className="h-4 w-4" aria-hidden="true" />
                          </span>
                          <div>
                            <span className="font-mono text-[10px] uppercase tracking-[0.14em] text-slate-400">
                              Milestone {item.step}
                            </span>
                            <p className="font-display text-sm font-semibold text-white">
                              {item.label}
                            </p>
                          </div>
                        </div>
                        <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                      </motion.li>
                    );
                  })}
                </ul>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

export default function UpskillCourseProgram() {
  const { isDark } = useThemeContext();
  const reduceMotion = useReducedMotion();
  // "Apply for New Batch" opens the shared "Apply for a Program" popup (the same one as the header's
  // Register button); the popup returns focus to the button that opened it when it closes.
  const { openApplication } = useEnrollment();
  const handleOpenModal = (course) => {
    openApplication(course);
  };

  return (
    <>
      <Seo
        title="Upskill Programs & Admissions"
        description="Explore Kini Edx Hub's upskilling programs, admissions process and career tracks in web development, AI/ML and cloud."
        path="/upskill-program"
      />
      <Navbar />
      <main
        id="main-content"
        className={`transition-colors ${
          isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
        }`}
      >
        <HeroSection onOpenModal={handleOpenModal} reduceMotion={reduceMotion} />
        <PublicCourseCatalog
          eyebrow="All Programs"
          showResultCount
          variant="programs"
          onOpenModal={handleOpenModal}
        />
        <InternshipSection onOpenModal={handleOpenModal} reduceMotion={reduceMotion} />
        <Suspense fallback={null}>
          <CareerRoadmapGenerator variant="programs" />
        </Suspense>
        <WhyKiniSection isDark={isDark} reduceMotion={reduceMotion} />
        <MentorsAndStoriesSection />
        <FAQSection isDark={isDark} reduceMotion={reduceMotion} />
        <FinalCTASection isDark={isDark} onOpenModal={handleOpenModal} reduceMotion={reduceMotion} />
      </main>
      <Suspense fallback={null}>
        <Footer compact />
      </Suspense>
    </>
  );
}
