import { motion, useReducedMotion } from "framer-motion";
import { FiArrowLeft, FiLock, FiShield, FiCheckCircle, FiAlertTriangle } from "react-icons/fi";
import { Link, useNavigate } from "react-router-dom";
import { BRAND } from "../theme";

const STEPS = [
  { id: 1, label: "Details" },
  { id: 2, label: "Payment" },
  { id: 3, label: "Complete" },
];

// Only claims the app can stand behind: no PCI or encryption-strength
// certifications are asserted here.
const trustItems = (demoMode) => [
  { icon: FiLock, text: "Secure checkout" },
  { icon: FiCheckCircle, text: "Verified by KINI Edutech" },
  { icon: FiShield, text: "Access only after institute approval" },
  ...(demoMode ? [{ icon: FiAlertTriangle, text: "Demo mode — no real payment", tone: "warning" }] : []),
];

const DEFAULT_SUBTITLE =
  "Submit your details and UPI payment proof. Course access follows payment verification and enrollment approval by the institute.";

const CheckoutHeader = ({
  currentStep = 1,
  demoMode = false,
  steps: stepList = STEPS,
  title = "Secure Your",
  accentTitle = "Enrollment",
  subtitle = DEFAULT_SUBTITLE,
  showTrust = true,
}) => {
  const navigate = useNavigate();
  const reduceMotion = useReducedMotion();

  return (
    <motion.header
      initial={reduceMotion ? false : { opacity: 0, y: -12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.4, ease: [0.22, 1, 0.36, 1] }}
      className="border-b border-white/10 bg-[#071A2B] py-6 text-white sm:py-8"
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        {/* Back + Breadcrumb row */}
        <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => navigate(-1)}
            className="group inline-flex min-h-[44px] items-center gap-2 text-sm font-medium text-slate-300 transition-colors hover:text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
          >
            <FiArrowLeft className="h-4 w-4 transition-transform group-hover:-translate-x-0.5" aria-hidden="true" />
            <span>Back</span>
          </button>

          <nav aria-label="Breadcrumb" className="hidden items-center gap-2 text-xs text-slate-400 sm:flex">
            <Link to="/" className="transition-colors hover:text-white hover:underline underline-offset-4">
              Home
            </Link>
            <span aria-hidden="true">/</span>
            <Link to="/programs" className="transition-colors hover:text-white hover:underline underline-offset-4">
              Programs
            </Link>
            <span aria-hidden="true">/</span>
            <span aria-current="page" className="font-semibold text-[#F39924]">
              Checkout
            </span>
          </nav>

          <div className="flex items-center gap-3 text-xs text-slate-300">
            <span className="inline-flex items-center gap-1.5">
              <FiLock className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
              <span className="hidden sm:inline">Secure checkout</span>
            </span>
            <span aria-hidden="true" className="hidden h-4 w-px bg-white/15 sm:block" />
            <span className="hidden items-center gap-1.5 sm:inline-flex">
              <FiShield className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
              Verified by KINI Edutech
            </span>
          </div>
        </div>

        {/* Heading */}
        <div className="max-w-3xl">
          <p className="font-mono text-xs font-medium uppercase tracking-[0.18em] text-[#F39924]">
            Enrollment Checkout
          </p>
          <h1
            className="mt-2 font-display text-2xl font-bold tracking-tight text-white sm:text-4xl"
            style={{ textWrap: "balance" }}
          >
            {title}{" "}
            <span style={{ color: BRAND.accent }}>{accentTitle}</span>
          </h1>
          <p className="mt-2.5 text-sm leading-relaxed text-slate-300 sm:text-base">
            {subtitle}
          </p>
        </div>

        {/* Step Progress Indicator */}
        <ol className="mt-6 flex items-center gap-0" aria-label="Enrollment steps">
          {stepList.map((step, idx) => {
            const isCompleted = step.id < currentStep;
            const isActive = step.id === currentStep;

            return (
              <li
                key={step.id}
                className="flex flex-1 items-center last:flex-none"
                aria-current={isActive ? "step" : undefined}
              >
                <div className="flex items-center gap-2.5">
                  <motion.div
                    initial={false}
                    animate={{ scale: isActive && !reduceMotion ? 1.04 : 1 }}
                    transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
                    className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full font-mono text-xs font-bold transition-colors ${
                      isCompleted
                        ? "bg-[#F39924] text-[#071A2B]"
                        : isActive
                          ? "border-2 border-[#F39924] bg-[#0F2E49] text-[#F39924] shadow-[0_0_0_4px_rgba(243,153,36,0.16)]"
                          : "border border-white/20 bg-[#0F2E49]/50 text-slate-400"
                    }`}
                  >
                    {isCompleted ? <FiCheckCircle className="h-4 w-4" aria-hidden="true" /> : `0${step.id}`}
                  </motion.div>
                  <span
                    className={`whitespace-nowrap text-xs font-semibold sm:text-sm ${
                      isActive ? "text-white" : isCompleted ? "text-slate-200 hidden sm:inline" : "text-slate-400 hidden sm:inline"
                    }`}
                  >
                    {step.label}
                  </span>
                </div>

                {idx < stepList.length - 1 && (
                  <div
                    aria-hidden="true"
                    className="relative mx-3 h-[2px] min-w-[20px] flex-1 overflow-hidden rounded-full bg-white/15 sm:mx-4 sm:min-w-[44px]"
                  >
                    <motion.div
                      initial={false}
                      animate={{ scaleX: isCompleted ? 1 : 0 }}
                      transition={reduceMotion ? { duration: 0 } : { duration: 0.35, ease: [0.22, 1, 0.36, 1] }}
                      style={{ originX: 0 }}
                      className="h-full w-full bg-[#F39924]"
                    />
                  </div>
                )}
              </li>
            );
          })}
        </ol>

        {/* Trust strip */}
        {showTrust && (
          <div className="mt-5 flex flex-wrap items-center gap-2.5">
            {trustItems(demoMode).map(({ icon: Icon, text, tone }) => (
              <div
                key={text}
                className={`flex items-center gap-2 rounded-full border px-3.5 py-1.5 text-xs font-medium ${
                  tone === "warning"
                    ? "border-[#F39924]/50 bg-[#F39924]/15 text-[#FBB454]"
                    : "border-white/10 bg-[#0F2E49] text-slate-200"
                }`}
              >
                <Icon className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                <span>{text}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </motion.header>
  );
};

export default CheckoutHeader;
