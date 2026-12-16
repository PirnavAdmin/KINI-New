import { Suspense, lazy, useCallback, useRef, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  ArrowUpRight,
  Building2,
  EyeOff,
  HelpCircle,
  Mail,
  MapPin,
  MessageCircle,
  Minus,
  Navigation,
  Phone,
  Plus,
  RefreshCw,
  ShieldCheck,
  Zap,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import GetInTouchFormFields from "@landing-shared/components/GetInTouchFormFields";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const Footer = lazy(() => import("@landing-shared/components/Footer"));

const EASE = [0.22, 1, 0.36, 1];

// Preserved from existing Contact.jsx; generic SaaS/enterprise wording flagged for business-team review.
const FAQS = [
  {
    icon: Zap,
    q: "How quickly can I get started?",
    a: "Immediately. After registering, you'll have instant access to all platform features.",
  },
  {
    icon: Building2,
    q: "Do you offer enterprise pricing?",
    a: "Yes. Contact our sales team for custom enterprise plans tailored to your organization's size and needs.",
  },
  {
    icon: RefreshCw,
    q: "Can I change my plan later?",
    a: "Absolutely. You can upgrade, downgrade, or cancel your subscription at any time.",
  },
  {
    icon: ShieldCheck,
    q: "Is my data secure?",
    a: "Enterprise-grade security with SOC 2 compliance, end-to-end encryption, and role-based access controls.",
  },
];

const OFFICE_ADDRESS =
  "407, Capital Park Building, Madhapur, Hyderabad, Telangana - 500081";

const MAP_SRC =
  "https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d15224.502453297702!2d78.36597487093385!3d17.453700905058!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3bcb91bdc55868d5%3A0xaf7031e24e2af1c!2sKini%20Edx%20Hub!5e0!3m2!1sen!2sin!4v1786613077461!5m2!1sen!2sin";

const DIRECTIONS_URL = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(
  `Kini Edx Hub, ${OFFICE_ADDRESS}`
)}`;

const STUDIO_TABS = [
  { id: "enquiry", label: "Send an Enquiry", shortLabel: "Enquiry", icon: Mail },
  { id: "location", label: "Our Location", shortLabel: "Location", icon: MapPin },
  { id: "faqs", label: "FAQs", shortLabel: "FAQs", icon: HelpCircle },
];

function LocationPanel({ isDark }) {
  const [showMap, setShowMap] = useState(false);
  const loadBtnRef = useRef(null);

  const handleHideMap = useCallback(() => {
    setShowMap(false);
    window.requestAnimationFrame(() => {
      loadBtnRef.current?.focus();
    });
  }, []);

  return (
    <div className="space-y-4">
      <div>
        <h2
          className={`font-display text-xl font-bold tracking-tight sm:text-2xl ${
            isDark ? "text-white" : "text-[#0F172A]"
          }`}
        >
          Office Location
        </h2>
        <p className={`mt-1 text-xs sm:text-sm ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
          Visit Kini Edx Hub in Madhapur, Hyderabad, or load the interactive map below.
        </p>
      </div>

      <div
        className={`overflow-hidden rounded-xl border ${
          isDark ? "border-white/12 bg-[#071A2B]/80" : "border-[#E2E8F0] bg-[#FAF9F6]"
        }`}
      >
        {showMap ? (
          <div className="relative h-[260px] w-full sm:h-[290px]">
            <iframe
              id="office-map-frame"
              title="Kini Edx Hub Office Location — Capital Park Building, Madhapur, Hyderabad"
              src={MAP_SRC}
              loading="lazy"
              referrerPolicy="no-referrer-when-downgrade"
              className="h-full w-full border-0"
              allowFullScreen
            />
          </div>
        ) : (
          <div className="flex flex-col items-center justify-center px-5 py-8 text-center sm:py-10">
            <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#F39924]/15 text-[#F39924]">
              <Navigation className="h-5 w-5" aria-hidden="true" />
            </span>
            <p
              className={`mt-3 font-mono text-[11px] font-semibold uppercase tracking-[0.14em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Illustrative Location Card
            </p>
            <h3
              className={`mt-1 font-display text-base font-bold sm:text-lg ${
                isDark ? "text-white" : "text-[#0F172A]"
              }`}
            >
              Kini Edx Hub &middot; Madhapur, Hyderabad
            </h3>
            <p
              className={`mt-1.5 max-w-md text-xs leading-relaxed ${
                isDark ? "text-slate-300" : "text-[#475569]"
              }`}
            >
              Load the interactive Google Maps embed on demand or open directions directly in
              Google Maps.
            </p>
            <div className="mt-5 flex flex-wrap justify-center gap-3">
              <button
                ref={loadBtnRef}
                type="button"
                aria-expanded={showMap}
                aria-controls="office-map-frame"
                onClick={() => setShowMap(true)}
                className="inline-flex min-h-[44px] cursor-pointer items-center gap-2 rounded-xl bg-[#F39924] px-5 py-2.5 text-xs font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
              >
                <MapPin className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Load Interactive Map</span>
              </button>
              <a
                href={DIRECTIONS_URL}
                target="_blank"
                rel="noopener noreferrer"
                className={`inline-flex min-h-[44px] items-center gap-1.5 rounded-xl border px-5 py-2.5 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                  isDark
                    ? "border-white/20 bg-white/[0.04] text-white hover:bg-white/10"
                    : "border-[#E2E8F0] bg-white text-[#0F172A] hover:border-[#133B5D]/40"
                }`}
              >
                <span>Open in Maps</span>
                <ArrowUpRight className="h-3.5 w-3.5" aria-hidden="true" />
              </a>
            </div>
          </div>
        )}

        <div
          className={`flex flex-col gap-3 border-t p-4 sm:flex-row sm:items-center sm:justify-between ${
            isDark ? "border-white/10" : "border-[#E2E8F0]"
          }`}
        >
          <div className="flex items-start gap-2.5">
            <MapPin
              className={`mt-0.5 h-4 w-4 shrink-0 ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
              aria-hidden="true"
            />
            <div>
              <p className={`text-xs leading-relaxed sm:text-sm ${isDark ? "text-slate-200" : "text-[#0F172A]"}`}>
                {OFFICE_ADDRESS}
              </p>
              {showMap && (
                <p className={`mt-0.5 text-[11px] ${isDark ? "text-slate-400" : "text-[#475569]"}`}>
                  If map tiles are blocked by browser privacy settings, use Open in Maps.
                </p>
              )}
            </div>
          </div>

          {showMap && (
            <div className="flex shrink-0 flex-wrap items-center gap-2">
              <button
                type="button"
                aria-expanded={showMap}
                aria-controls="office-map-frame"
                onClick={handleHideMap}
                className={`inline-flex min-h-[44px] cursor-pointer items-center gap-1.5 rounded-xl border px-4 py-2 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                  isDark
                    ? "border-white/20 text-white hover:bg-white/10"
                    : "border-[#E2E8F0] bg-white text-[#0F172A] hover:border-[#133B5D]/40"
                }`}
              >
                <EyeOff className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Hide Map</span>
              </button>
              <a
                href={DIRECTIONS_URL}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[44px] items-center gap-1.5 rounded-xl bg-[#F39924] px-4 py-2 text-xs font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
              >
                <span>Get Directions</span>
                <ArrowUpRight className="h-3.5 w-3.5" aria-hidden="true" />
              </a>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

function FaqsPanel({ isDark, reduceMotion }) {
  const [openIndex, setOpenIndex] = useState(0);

  return (
    <div className="space-y-4">
      <div>
        <h2
          className={`font-display text-xl font-bold tracking-tight sm:text-2xl ${
            isDark ? "text-white" : "text-[#0F172A]"
          }`}
        >
          Frequently Asked Questions
        </h2>
        <p className={`mt-1 text-xs sm:text-sm ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
          Quick answers about getting started, enterprise plans, and platform security.
        </p>
      </div>

      <div
        className={`divide-y rounded-xl border ${
          isDark
            ? "divide-white/10 border-white/12 bg-[#071A2B]/60"
            : "divide-[#E2E8F0] border-[#E2E8F0] bg-[#FAF9F6]"
        }`}
      >
        {FAQS.map((item, idx) => {
          const isOpen = openIndex === idx;
          const Icon = item.icon;
          const panelId = `contact-faq-panel-${idx}`;

          return (
            <div key={item.q}>
              <button
                type="button"
                aria-expanded={isOpen}
                aria-controls={panelId}
                onClick={() => setOpenIndex(isOpen ? -1 : idx)}
                className="flex min-h-[52px] w-full cursor-pointer items-center justify-between gap-3 px-4 py-3 text-left transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-[#F39924]"
              >
                <span className="flex items-center gap-3">
                  <span
                    className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-lg ${
                      isOpen
                        ? "bg-[#F39924]/20 text-[#F39924]"
                        : isDark
                          ? "bg-white/[0.06] text-slate-300"
                          : "bg-[#133B5D]/8 text-[#133B5D]"
                    }`}
                  >
                    <Icon className="h-4 w-4" aria-hidden="true" />
                  </span>
                  <span
                    className={`font-display text-sm font-semibold ${
                      isDark ? "text-white" : "text-[#0F172A]"
                    }`}
                  >
                    {item.q}
                  </span>
                </span>

                <span
                  aria-hidden="true"
                  className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full border ${
                    isDark
                      ? "border-white/15 text-slate-300"
                      : "border-[#E2E8F0] bg-white text-[#475569]"
                  }`}
                >
                  {isOpen ? <Minus className="h-3.5 w-3.5" /> : <Plus className="h-3.5 w-3.5" />}
                </span>
              </button>

              <AnimatePresence initial={false}>
                {isOpen && (
                  <motion.div
                    id={panelId}
                    initial={reduceMotion ? false : { height: 0, opacity: 0 }}
                    animate={{ height: "auto", opacity: 1 }}
                    exit={reduceMotion ? { opacity: 0 } : { height: 0, opacity: 0 }}
                    transition={{ duration: reduceMotion ? 0.01 : 0.24, ease: EASE }}
                    className="overflow-hidden"
                  >
                    <p
                      className={`px-4 pb-4 pl-[3.75rem] text-xs leading-relaxed sm:text-sm ${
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
  );
}

export default function Contact() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [activeTab, setActiveTab] = useState("enquiry");
  const tabRefs = useRef([]);
  const workspaceRef = useRef(null);

  const handleTabKeyDown = useCallback((event, index) => {
    const total = STUDIO_TABS.length;
    let nextIndex = null;

    if (event.key === "ArrowRight") {
      nextIndex = (index + 1) % total;
    } else if (event.key === "ArrowLeft") {
      nextIndex = (index - 1 + total) % total;
    } else if (event.key === "Home") {
      nextIndex = 0;
    } else if (event.key === "End") {
      nextIndex = total - 1;
    }

    if (nextIndex !== null) {
      event.preventDefault();
      setActiveTab(STUDIO_TABS[nextIndex].id);
      tabRefs.current[nextIndex]?.focus();
    }
  }, []);

  const handleOpenLocationTab = useCallback(() => {
    setActiveTab("location");
    if (window.innerWidth < 1024 && workspaceRef.current) {
      workspaceRef.current.scrollIntoView({
        behavior: shouldReduceMotion ? "auto" : "smooth",
        block: "start",
      });
    }
  }, [shouldReduceMotion]);

  const enterProps = (delay = 0) =>
    shouldReduceMotion
      ? {}
      : {
          initial: { y: 20, opacity: 0 },
          animate: { y: 0, opacity: 1 },
          transition: { duration: 0.6, delay, ease: EASE },
        };

  return (
    <div
      className={`min-h-screen transition-colors duration-300 ${
        isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <Seo
        title="Contact Us"
        description="Get in touch with Kini Edx Hub for training enquiries, admissions guidance, enterprise upskilling, or office directions in Madhapur, Hyderabad."
        path="/contact"
      />
      <Navbar />

      <main id="main-content">
        <section
          aria-labelledby="contact-studio-heading"
          className="relative overflow-x-clip py-8 pb-14 sm:py-10 sm:pb-16 lg:min-h-[calc(100svh-4.5rem)] lg:py-10"
        >
          {/* Subtle Decorative Ambient Background */}
          <div aria-hidden="true" className="pointer-events-none absolute inset-0 overflow-hidden">
            <div
              className="absolute inset-0"
              style={{
                background: isDark
                  ? "radial-gradient(48% 54% at 14% 24%, rgba(243,153,36,0.09) 0%, transparent 70%), radial-gradient(52% 58% at 86% 68%, rgba(19,59,93,0.45) 0%, transparent 72%)"
                  : "radial-gradient(48% 54% at 14% 24%, rgba(243,153,36,0.08) 0%, transparent 70%), radial-gradient(52% 58% at 86% 68%, rgba(19,59,93,0.06) 0%, transparent 72%)",
              }}
            />
            <svg
              viewBox="0 0 1440 120"
              preserveAspectRatio="none"
              className={`absolute inset-x-0 bottom-0 h-20 w-full ${
                isDark ? "opacity-45" : "opacity-25"
              }`}
            >
              <path
                d="M0,84 C260,34 520,104 780,68 C1040,32 1260,90 1440,54 L1440,120 L0,120 Z"
                fill={isDark ? "rgba(243, 153, 36, 0.12)" : "rgba(19, 59, 93, 0.06)"}
              />
            </svg>
          </div>

          <div className="relative z-10 mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
            <div className="grid items-start gap-8 lg:grid-cols-12 lg:items-center lg:gap-10">
              {/* Left Column (~40%): Editorial Contact Details & WhatsApp */}
              <div className="lg:col-span-5">
                <motion.p
                  {...enterProps(0)}
                  className={`font-mono text-xs font-semibold uppercase tracking-[0.2em] ${
                    isDark ? "text-[#F39924]" : "text-[#B6630F]"
                  }`}
                >
                  Contact Kini Edx Hub
                </motion.p>

                <motion.h1
                  id="contact-studio-heading"
                  {...enterProps(0.08)}
                  className={`mt-3 font-display text-[2.15rem] font-bold leading-[1.08] tracking-tight sm:text-[2.75rem] lg:text-[3.1rem] ${
                    isDark ? "text-white" : "text-[#0F172A]"
                  }`}
                  style={{ textWrap: "balance" }}
                >
                  Let&apos;s start a{" "}
                  <span className="relative inline-block text-[#F39924]">
                    conversation.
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

                <motion.p
                  {...enterProps(0.16)}
                  className={`mt-3.5 max-w-md text-sm leading-relaxed sm:text-[15px] ${
                    isDark ? "text-slate-300" : "text-[#475569]"
                  }`}
                >
                  Have a question, need support, or want to discuss your learning journey?
                  We&apos;re here to help you take the next step.
                </motion.p>

                {/* Three Compact Contact Info Rows */}
                <motion.div
                  {...enterProps(0.24)}
                  className={`mt-6 divide-y border-y ${
                    isDark
                      ? "divide-white/10 border-white/10"
                      : "divide-[#E2E8F0] border-[#E2E8F0]"
                  }`}
                >
                  <a
                    href="mailto:contact@kiniedx.com"
                    className="group flex min-h-[56px] items-center gap-3.5 py-3 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                  >
                    <span
                      className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border transition-colors ${
                        isDark
                          ? "border-white/12 bg-[#0F2E49] text-[#F39924] group-hover:border-[#F39924]/50"
                          : "border-[#E2E8F0] bg-white text-[#B6630F] group-hover:border-[#F39924]"
                      }`}
                    >
                      <Mail className="h-4.5 w-4.5" aria-hidden="true" />
                    </span>
                    <span className="min-w-0">
                      <span
                        className={`block text-[11px] font-medium ${
                          isDark ? "text-slate-400" : "text-[#475569]"
                        }`}
                      >
                        Email us
                      </span>
                      <span
                        className={`block truncate text-sm font-semibold group-hover:text-[#F39924] ${
                          isDark ? "text-white" : "text-[#0F172A]"
                        }`}
                      >
                        contact@kiniedx.com
                      </span>
                    </span>
                  </a>

                  <a
                    href="tel:+919000198239"
                    className="group flex min-h-[56px] items-center gap-3.5 py-3 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                  >
                    <span
                      className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border transition-colors ${
                        isDark
                          ? "border-white/12 bg-[#0F2E49] text-[#F39924] group-hover:border-[#F39924]/50"
                          : "border-[#E2E8F0] bg-white text-[#B6630F] group-hover:border-[#F39924]"
                      }`}
                    >
                      <Phone className="h-4.5 w-4.5" aria-hidden="true" />
                    </span>
                    <span className="min-w-0">
                      <span
                        className={`block text-[11px] font-medium ${
                          isDark ? "text-slate-400" : "text-[#475569]"
                        }`}
                      >
                        Call us
                      </span>
                      <span
                        className={`block text-sm font-semibold group-hover:text-[#F39924] ${
                          isDark ? "text-white" : "text-[#0F172A]"
                        }`}
                      >
                        +91 90001 98239
                      </span>
                    </span>
                  </a>

                  <button
                    type="button"
                    onClick={handleOpenLocationTab}
                    className="group flex min-h-[56px] w-full cursor-pointer items-center gap-3.5 py-3 text-left transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                  >
                    <span
                      className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border transition-colors ${
                        isDark
                          ? "border-white/12 bg-[#0F2E49] text-[#F39924] group-hover:border-[#F39924]/50"
                          : "border-[#E2E8F0] bg-white text-[#B6630F] group-hover:border-[#F39924]"
                      }`}
                    >
                      <MapPin className="h-4.5 w-4.5" aria-hidden="true" />
                    </span>
                    <span className="min-w-0">
                      <span
                        className={`block text-[11px] font-medium ${
                          isDark ? "text-slate-400" : "text-[#475569]"
                        }`}
                      >
                        Visit our office
                      </span>
                      <span
                        className={`block text-xs font-semibold leading-snug group-hover:text-[#F39924] sm:text-sm ${
                          isDark ? "text-white" : "text-[#0F172A]"
                        }`}
                      >
                        {OFFICE_ADDRESS}
                      </span>
                    </span>
                  </button>
                </motion.div>

                {/* Connect on WhatsApp Button */}
                <motion.div {...enterProps(0.32)} className="mt-5">
                  <a
                    href="https://wa.me/919000198239"
                    target="_blank"
                    rel="noopener noreferrer"
                    className={`inline-flex min-h-[46px] w-full items-center justify-between gap-3 rounded-xl border px-4 py-2.5 text-sm font-semibold transition-all duration-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:max-w-sm ${
                      isDark
                        ? "border-emerald-400/35 bg-emerald-950/50 text-emerald-100 hover:border-emerald-400/70 hover:bg-emerald-900/50"
                        : "border-emerald-600/30 bg-emerald-50 text-emerald-950 hover:border-emerald-600/60 hover:bg-emerald-100"
                    }`}
                  >
                    <span className="flex items-center gap-2.5">
                      <MessageCircle
                        className={`h-4.5 w-4.5 ${
                          isDark ? "text-emerald-400" : "text-emerald-700"
                        }`}
                        aria-hidden="true"
                      />
                      <span>Connect on WhatsApp</span>
                    </span>
                    <ArrowUpRight
                      className={`h-4 w-4 ${isDark ? "text-emerald-400" : "text-emerald-700"}`}
                      aria-hidden="true"
                    />
                  </a>
                </motion.div>
              </div>

              {/* Right Column (~60%): Unified Interactive Contact Studio Panel */}
              <motion.div
                ref={workspaceRef}
                {...enterProps(0.18)}
                className="lg:col-span-7"
              >
                <div
                  className={`rounded-2xl border p-4 shadow-xl backdrop-blur-md sm:p-6 ${
                    isDark
                      ? "border-white/12 bg-[#0B2237]/92 shadow-[0_24px_60px_-24px_rgba(0,0,0,0.65)]"
                      : "border-[#E2E8F0] bg-white shadow-[0_20px_50px_-24px_rgba(15,23,42,0.12)]"
                  }`}
                >
                  {/* Segmented Tablist */}
                  <div
                    role="tablist"
                    aria-label="Contact studio sections"
                    className={`mb-5 grid grid-cols-3 gap-1.5 rounded-xl border p-1 ${
                      isDark
                        ? "border-white/10 bg-[#071A2B]/85"
                        : "border-[#E2E8F0] bg-[#FAF9F6]"
                    }`}
                  >
                    {STUDIO_TABS.map((tab, idx) => {
                      const Icon = tab.icon;
                      const isSelected = activeTab === tab.id;
                      return (
                        <button
                          key={tab.id}
                          ref={(el) => {
                            tabRefs.current[idx] = el;
                          }}
                          id={`contact-tab-${tab.id}`}
                          type="button"
                          role="tab"
                          aria-selected={isSelected}
                          aria-controls={`contact-panel-${tab.id}`}
                          tabIndex={isSelected ? 0 : -1}
                          onClick={() => setActiveTab(tab.id)}
                          onKeyDown={(e) => handleTabKeyDown(e, idx)}
                          className={`relative flex min-h-[44px] cursor-pointer items-center justify-center gap-2 rounded-lg px-2 py-2 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] sm:px-3 sm:text-[13px] ${
                            isSelected
                              ? "text-[#071A2B]"
                              : isDark
                                ? "text-slate-300 hover:text-white"
                                : "text-[#475569] hover:text-[#0F172A]"
                          }`}
                        >
                          {isSelected && (
                            <motion.span
                              layoutId="contact-studio-tab-pill"
                              transition={
                                shouldReduceMotion
                                  ? { duration: 0.01 }
                                  : { duration: 0.28, ease: EASE }
                              }
                              aria-hidden="true"
                              className="absolute inset-0 rounded-lg bg-[#F39924] shadow-sm"
                            />
                          )}
                          <Icon className="relative z-10 h-4 w-4 shrink-0" aria-hidden="true" />
                          <span className="relative z-10 hidden sm:inline">{tab.label}</span>
                          <span className="relative z-10 sm:hidden">{tab.shortLabel}</span>
                        </button>
                      );
                    })}
                  </div>

                  {/* Tab 1: Send an Enquiry (kept mounted to preserve form state across tab changes) */}
                  <div
                    id="contact-panel-enquiry"
                    role="tabpanel"
                    aria-labelledby="contact-tab-enquiry"
                    hidden={activeTab !== "enquiry"}
                  >
                    <motion.div
                      animate={
                        shouldReduceMotion
                          ? { opacity: activeTab === "enquiry" ? 1 : 0 }
                          : {
                              opacity: activeTab === "enquiry" ? 1 : 0,
                              x: activeTab === "enquiry" ? 0 : -12,
                            }
                      }
                      transition={{ duration: shouldReduceMotion ? 0.01 : 0.25, ease: EASE }}
                    >
                      <GetInTouchFormFields heading="Send us a message" variant="studio" />
                    </motion.div>
                  </div>

                  {/* Tab 2 & Tab 3: Our Location & FAQs */}
                  <AnimatePresence mode="wait" initial={false}>
                    {activeTab === "location" && (
                      <motion.div
                        key="location"
                        id="contact-panel-location"
                        role="tabpanel"
                        aria-labelledby="contact-tab-location"
                        initial={shouldReduceMotion ? false : { opacity: 0, x: 16 }}
                        animate={{ opacity: 1, x: 0 }}
                        exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, x: -16 }}
                        transition={{ duration: shouldReduceMotion ? 0.01 : 0.26, ease: EASE }}
                      >
                        <LocationPanel isDark={isDark} />
                      </motion.div>
                    )}

                    {activeTab === "faqs" && (
                      <motion.div
                        key="faqs"
                        id="contact-panel-faqs"
                        role="tabpanel"
                        aria-labelledby="contact-tab-faqs"
                        initial={shouldReduceMotion ? false : { opacity: 0, x: 16 }}
                        animate={{ opacity: 1, x: 0 }}
                        exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, x: -16 }}
                        transition={{ duration: shouldReduceMotion ? 0.01 : 0.26, ease: EASE }}
                      >
                        <FaqsPanel isDark={isDark} reduceMotion={shouldReduceMotion} />
                      </motion.div>
                    )}
                  </AnimatePresence>
                </div>
              </motion.div>
            </div>
          </div>
        </section>
      </main>

      <Suspense fallback={null}>
        <Footer compact />
      </Suspense>
    </div>
  );
}
