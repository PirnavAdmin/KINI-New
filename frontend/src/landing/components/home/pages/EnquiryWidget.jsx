import { useCallback, useEffect, useRef, useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { AlertCircle, Award, Briefcase, CheckCircle2, Code2, FileText, GraduationCap, Loader2, MonitorPlay, Rocket, Target, Trophy, Users, Wrench, X } from "lucide-react";
import useFocusTrap from "@landing-shared/components/navbar/useFocusTrap";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { submitGetInTouch } from "@landing-shared/services/getInTouchService";

const EASE = [0.22, 1, 0.36, 1];

const MODAL_VARIANTS = {
  career: {
    subject: "Career growth session request",
    eyebrow: "Career Advisory",
    leftTitleLead: "Talk to our",
    leftTitleAccent: "Advisor",
    leftSublabel: "And Get",
    formHeading: "Book a FREE Career Growth Session!",
    formDescription: "Share your details and our advisor team will connect with you.",
    submitLabel: "Register For Career Growth",
    benefits: [
      { icon: Rocket, text: "Personalized Career Roadmap" },
      { icon: Award, text: "Free Career Counseling" },
      { icon: GraduationCap, text: "Free Access to Master Classes" },
      { icon: Trophy, text: "Get Job-Ready and Stay Ahead" },
    ],
  },
  internship: {
    subject: "Internship enquiry",
    eyebrow: "Internship Opportunities",
    leftTitleLead: "Start your",
    leftTitleAccent: "Internship Journey",
    leftSublabel: "Program Highlights",
    formHeading: "Enquire About an Internship",
    formDescription: "Share your details to learn more about internship opportunities.",
    submitLabel: "Submit Internship Enquiry",
    benefits: [
      { icon: Code2, text: "Real Project Experience" },
      { icon: Users, text: "Mentor Support" },
      { icon: Wrench, text: "Practical Learning" },
      { icon: Award, text: "Internship Certification" },
    ],
  },
  placement: {
    subject: "Placement assistance enquiry",
    eyebrow: "Career & Placement Support",
    leftTitleLead: "Take Your Next",
    leftTitleAccent: "Career Step",
    leftSublabel: "Placement Support",
    formHeading: "Enquire About Placement Assistance",
    formDescription:
      "Share your details to learn more about placement support and career opportunities.",
    submitLabel: "Submit Placement Enquiry",
    benefits: [
      { icon: Target, text: "Career Guidance & Role Mapping" },
      { icon: FileText, text: "Resume & Portfolio Reviews" },
      { icon: MonitorPlay, text: "Mock Interviews & Technical Prep" },
      { icon: Briefcase, text: "Hiring Drives & Employer Connect" },
    ],
  },
  courses: {
    subject: "Course enquiry",
    eyebrow: "Course Advisory",
    leftTitleLead: "Find Your Next",
    leftTitleAccent: "Learning Path",
    leftSublabel: "Course Advisory",
    formHeading: "Talk to a Course Advisor",
    formDescription:
      "Share your details to explore suitable courses and learning options.",
    submitLabel: "Submit Course Enquiry",
    benefits: [
      { icon: Users, text: "Live Mentor-Led Cohorts" },
      { icon: Code2, text: "Hands-on Real Projects" },
      { icon: Briefcase, text: "Structured Internship Path" },
      { icon: Target, text: "Dedicated Placement Support" },
    ],
  },
};

const EXPERIENCE_OPTIONS = ["Fresher", "1 Year", "2 Years", "3+ Years"];
const CITY_PLACEHOLDER = "Select City";
const CITY_OPTIONS = [CITY_PLACEHOLDER, "Hyderabad", "Bangalore", "Chennai"];
const EMPTY_FORM = { name: "", email: "", mobileNumber: "", experience: "Fresher", city: CITY_PLACEHOLDER, terms: false };

// Same rules as the API (GetInTouchDtoValidator), so a refused request is rare.
function validateEnquiry(form) {
  const errors = {};
  const name = form.name.trim();
  const email = form.email.trim();
  if (!name) errors.name = "Enter your name.";
  else if (name.length > 100) errors.name = "Keep your name under 100 characters.";
  if (!email) errors.email = "Enter your email address.";
  else if (email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) errors.email = "Enter a valid email address.";
  if (!/^[6-9]\d{9}$/.test(form.mobileNumber)) errors.mobileNumber = "Enter a valid 10-digit mobile number.";
  if (!form.city || form.city === CITY_PLACEHOLDER) errors.city = "Select your city.";
  if (!form.terms) errors.terms = "Please accept the Terms and Conditions.";
  return errors;
}

// The API answers validation problems as { errors: { Name: ["..."], MobileNumber: [...] } }.
const API_FIELDS = { name: "name", email: "email", mobilenumber: "mobileNumber" };
function apiErrors(error) {
  const fields = {};
  const raw = error?.response?.data?.errors;
  if (raw && typeof raw === "object") {
    for (const [key, messages] of Object.entries(raw)) {
      const field = API_FIELDS[key.toLowerCase()];
      if (field) fields[field] = Array.isArray(messages) ? messages[0] : String(messages);
    }
  }
  return fields;
}

const EnquiryWidget = ({
  isOpen: controlledIsOpen,
  onClose: controlledOnClose,
  variant = "career",
}) => {
  const copy = MODAL_VARIANTS[variant] || MODAL_VARIANTS.career;
  const { pathname } = useLocation();
  const [form, setForm] = useState(EMPTY_FORM);
  const [errors, setErrors] = useState({});
  const [status, setStatus] = useState("idle"); // idle | submitting | success | error
  const [submitError, setSubmitError] = useState("");
  const submitLockRef = useRef(false);
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  const [internalShow, setInternalShow] = useState(false);
  const previousFocusRef = useRef(null);

  const isControlled = controlledIsOpen !== undefined;
  const show = isControlled ? controlledIsOpen : internalShow;

  const handleClose = useCallback(() => {
    if (isControlled) controlledOnClose?.();
    else setInternalShow(false);
  }, [controlledOnClose, isControlled]);

  // A fresh form each time the window opens (and after a sent enquiry).
  const [openedFor, setOpenedFor] = useState(show);
  if (openedFor !== show) {
    setOpenedFor(show);
    if (show) {
      setForm(EMPTY_FORM);
      setErrors({});
      setStatus("idle");
      setSubmitError("");
    }
  }

  const setField = (field) => (event) => {
    const value = event.target.type === "checkbox" ? event.target.checked
      : field === "mobileNumber" ? event.target.value.replace(/\D/g, "").slice(0, 10)
        : event.target.value;
    setForm((current) => ({ ...current, [field]: value }));
    setErrors((current) => (current[field] ? { ...current, [field]: undefined } : current));
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    if (submitLockRef.current) return;
    const found = validateEnquiry(form);
    setErrors(found);
    setSubmitError("");
    const first = ["name", "email", "mobileNumber", "city", "terms"].find((field) => found[field]);
    if (first) {
      document.getElementById(`enq-${first === "mobileNumber" ? "phone" : first}`)?.focus();
      return;
    }
    submitLockRef.current = true;
    setStatus("submitting");
    try {
      await submitGetInTouch({
        name: form.name.trim(),
        email: form.email.trim(),
        mobileNumber: form.mobileNumber,
        subject: copy.subject,
        message: [`${copy.formHeading}`, `Experience: ${form.experience}`, `City: ${form.city}`, `Page: ${pathname}`].join("\n"),
      });
      setStatus("success");
    } catch (error) {
      const fields = apiErrors(error);
      setErrors(fields);
      setStatus("error");
      setSubmitError(Object.keys(fields).length
        ? "Please correct the highlighted details."
        : error?.response
          ? "We couldn't send your enquiry. Please try again."
          : "We couldn't reach the server. Check your connection and try again.");
    } finally {
      submitLockRef.current = false;
    }
  };

  const fieldError = (field) => (errors[field] ? (
    <p id={`enq-${field}-error`} role="alert" className="mt-1 text-xs font-medium text-red-500">{errors[field]}</p>
  ) : null);
  const invalid = (field) => (errors[field] ? { "aria-invalid": true, "aria-describedby": `enq-${field}-error` } : {});

  // Auto-show timer (uncontrolled mode only — backward compatibility)
  useEffect(() => {
    if (isControlled) return undefined;
    const timer = window.setTimeout(() => setInternalShow(true), 3000);
    return () => window.clearTimeout(timer);
  }, [isControlled]);

  // Body scroll lock
  useEffect(() => {
    if (show) {
      document.body.style.overflow = "hidden";
    }
    return () => {
      document.body.style.overflow = "";
    };
  }, [show]);

  // Save and restore focus
  useEffect(() => {
    if (show) {
      previousFocusRef.current = document.activeElement;
    } else if (
      previousFocusRef.current &&
      typeof previousFocusRef.current.focus === "function"
    ) {
      previousFocusRef.current.focus();
      previousFocusRef.current = null;
    }
  }, [show]);

  // Escape key closes the widget
  useEffect(() => {
    if (!show) return undefined;
    const handleKeyDown = (e) => {
      if (e.key === "Escape") handleClose();
    };
    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, [show, handleClose]);

  const focusTrapRef = useFocusTrap(show);

  const inputClasses = [
    "h-11 w-full rounded-xl border px-3.5 text-sm outline-none transition-colors duration-200",
    "focus:ring-2 focus:ring-[#F39924]/25 focus:border-[#F39924]",
    isDark
      ? "border-white/15 bg-[#071A2B] text-white placeholder:text-slate-400 hover:border-white/30"
      : "border-[#CBD5E1] bg-[#FAF9F6] text-[#0F172A] placeholder:text-slate-400 hover:border-[#133B5D]/40",
  ].join(" ");

  const labelClasses = [
    "mb-1.5 block text-xs font-semibold tracking-wide",
    isDark ? "text-slate-200" : "text-[#133B5D]",
  ].join(" ");

  const selectStyle = {
    colorScheme: isDark ? "dark" : "light",
    backgroundColor: isDark ? "#071A2B" : "#FAF9F6",
    color: isDark ? "#FFFFFF" : "#0F172A",
  };

  const optionStyle = {
    backgroundColor: isDark ? "#0B2237" : "#FFFFFF",
    color: isDark ? "#FFFFFF" : "#0F172A",
  };

  return (
    <AnimatePresence>
      {show && (
        <div className="fixed inset-0 z-[9999] flex items-center justify-center p-3 sm:p-5">
          {/* Backdrop */}
          <motion.div
            initial={shouldReduceMotion ? false : { opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: shouldReduceMotion ? 0.01 : 0.35, ease: "easeOut" }}
            className="absolute inset-0 bg-[#071A2B]/75 backdrop-blur-sm"
            onClick={handleClose}
          />

          {/* Modal Dialog */}
          <motion.div
            ref={focusTrapRef}
            initial={shouldReduceMotion ? false : { opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, scale: 0.95 }}
            transition={{ duration: shouldReduceMotion ? 0.01 : 0.35, ease: EASE }}
            role="dialog"
            aria-modal="true"
            aria-labelledby="enquiry-modal-heading"
            style={{ colorScheme: isDark ? "dark" : "light" }}
            className={`relative grid max-h-[92svh] w-full max-w-[980px] overflow-y-auto rounded-2xl border shadow-2xl lg:grid-cols-[36%_64%] lg:overflow-hidden ${
              isDark
                ? "border-white/15 bg-[#0F2E49] text-white"
                : "border-[#E2E8F0] bg-white text-[#0F172A]"
            }`}
          >
            {/* Accessible Circular Close Button */}
            <button
              type="button"
              onClick={handleClose}
              aria-label="Close consultation form"
              className={`absolute top-3.5 right-3.5 z-50 flex h-11 w-11 cursor-pointer items-center justify-center rounded-full border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                isDark
                  ? "border-white/15 bg-[#071A2B]/80 text-slate-200 hover:border-[#F39924] hover:text-white"
                  : "border-[#E2E8F0] bg-white text-[#0F172A] shadow-sm hover:border-[#133B5D]"
              }`}
            >
              <X className="h-4.5 w-4.5" aria-hidden="true" />
            </button>

            {/* Left Panel (Deep Navy Brand Anchor; second on mobile so form comes first) */}
            <div className="order-2 flex flex-col justify-center bg-[#071A2B] p-6 text-white sm:p-8 lg:order-1">
              <p className="font-mono text-[11px] font-semibold uppercase tracking-[0.2em] text-[#F39924]">
                {copy.eyebrow}
              </p>
              <h2 className="mt-2 font-display text-2xl font-bold leading-tight text-white sm:text-3xl">
                {copy.leftTitleLead}{" "}
                <span className="text-[#F39924]">{copy.leftTitleAccent}</span>
              </h2>
              <p className="mt-3 font-mono text-xs font-semibold uppercase tracking-[0.16em] text-slate-300">
                {copy.leftSublabel}
              </p>

              <ul className="mt-5 space-y-3.5">
                {copy.benefits.map((benefit, idx) => {
                  const Icon = benefit.icon;
                  return (
                    <motion.li
                      key={benefit.text}
                      initial={shouldReduceMotion ? false : { opacity: 0, x: -10 }}
                      animate={{ opacity: 1, x: 0 }}
                      transition={{
                        duration: shouldReduceMotion ? 0.01 : 0.35,
                        delay: shouldReduceMotion ? 0 : 0.08 + idx * 0.06,
                        ease: EASE,
                      }}
                      className="flex items-center gap-3 text-sm text-slate-100"
                    >
                      <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border border-[#F39924]/35 bg-[#F39924]/15 text-[#F39924]">
                        <Icon className="h-4 w-4" aria-hidden="true" />
                      </span>
                      <span>{benefit.text}</span>
                    </motion.li>
                  );
                })}
              </ul>
            </div>

            {/* Right Panel (Form-first on mobile) */}
            <form
              onSubmit={handleSubmit}
              noValidate
              aria-busy={status === "submitting"}
              className="order-1 p-6 pt-14 sm:p-8 lg:order-2 lg:pr-14"
            >
              <h2
                id="enquiry-modal-heading"
                className={`font-display text-xl font-bold tracking-tight sm:text-2xl ${
                  isDark ? "text-white" : "text-[#0F172A]"
                }`}
              >
                {copy.formHeading}
              </h2>
              <p
                className={`mt-1 text-xs sm:text-sm ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                {copy.formDescription}
              </p>

              {status === "success" ? (
                <div role="status" className={`mt-6 rounded-2xl border p-5 ${isDark ? "border-emerald-400/30 bg-emerald-500/10" : "border-emerald-200 bg-emerald-50"}`}>
                  <div className="flex items-start gap-3">
                    <CheckCircle2 className="mt-0.5 h-6 w-6 shrink-0 text-emerald-500" aria-hidden="true" />
                    <div>
                      <p className={`font-display text-base font-semibold ${isDark ? "text-white" : "text-[#0F172A]"}`}>Thank you! Your enquiry has been sent.</p>
                      <p className={`mt-1 text-sm ${isDark ? "text-slate-300" : "text-[#475569]"}`}>Our team will contact you shortly on the number and email you shared.</p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={handleClose}
                    className="mt-5 inline-flex min-h-[46px] w-full items-center justify-center rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                  >
                    Close
                  </button>
                </div>
              ) : (
              <>
              <div className="mt-5 grid gap-4 md:grid-cols-2">
                {/* Your Name */}
                <div>
                  <label htmlFor="enq-name" className={labelClasses}>
                    Your Name <span className="text-red-500">*</span>
                  </label>
                  <input
                    id="enq-name"
                    type="text"
                    required
                    autoComplete="name"
                    maxLength={100}
                    value={form.name}
                    onChange={setField("name")}
                    {...invalid("name")}
                    placeholder="Your Name"
                    className={inputClasses}
                  />
                  {fieldError("name")}
                </div>

                {/* Email Address */}
                <div>
                  <label htmlFor="enq-email" className={labelClasses}>
                    Email Address <span className="text-red-500">*</span>
                  </label>
                  <input
                    id="enq-email"
                    type="email"
                    required
                    autoComplete="email"
                    maxLength={254}
                    value={form.email}
                    onChange={setField("email")}
                    {...invalid("email")}
                    placeholder="Email Address"
                    className={inputClasses}
                  />
                  {fieldError("email")}
                </div>

                {/* Mobile Number */}
                <div>
                  <label htmlFor="enq-phone" className={labelClasses}>
                    Mobile Number <span className="text-red-500">*</span>
                  </label>
                  <input
                    id="enq-phone"
                    type="tel"
                    inputMode="numeric"
                    required
                    autoComplete="tel-national"
                    value={form.mobileNumber}
                    onChange={setField("mobileNumber")}
                    {...invalid("mobileNumber")}
                    placeholder="10-digit Mobile Number"
                    className={inputClasses}
                  />
                  {fieldError("mobileNumber")}
                </div>

                {/* Experience */}
                <div>
                  <label htmlFor="enq-experience" className={labelClasses}>
                    Experience <span className="text-red-500">*</span>
                  </label>
                  <select
                    id="enq-experience"
                    required
                    value={form.experience}
                    onChange={setField("experience")}
                    style={selectStyle}
                    className={inputClasses}
                  >
                    {EXPERIENCE_OPTIONS.map((opt) => (
                      <option key={opt} value={opt} style={optionStyle}>
                        {opt}
                      </option>
                    ))}
                  </select>
                </div>

                {/* City */}
                <div className="md:col-span-2">
                  <label htmlFor="enq-city" className={labelClasses}>
                    City <span className="text-red-500">*</span>
                  </label>
                  <select
                    id="enq-city"
                    required
                    value={form.city}
                    onChange={setField("city")}
                    {...invalid("city")}
                    style={selectStyle}
                    className={inputClasses}
                  >
                    {CITY_OPTIONS.map((city) => (
                      <option key={city} value={city} disabled={city === CITY_PLACEHOLDER} style={optionStyle}>
                        {city}
                      </option>
                    ))}
                  </select>
                  {fieldError("city")}
                </div>
              </div>

              {/* Terms and Conditions */}
              <div className="mt-4 flex items-center gap-3">
                <input
                  id="enq-terms"
                  type="checkbox"
                  required
                  checked={form.terms}
                  onChange={setField("terms")}
                  {...invalid("terms")}
                  className="h-4 w-4 shrink-0 cursor-pointer accent-[#F39924]"
                />
                <label
                  htmlFor="enq-terms"
                  className={`cursor-pointer text-xs sm:text-sm ${
                    isDark ? "text-slate-300" : "text-[#475569]"
                  }`}
                >
                  I agree to the{" "}
                  <Link
                    to="/terms-conditions"
                    onClick={handleClose}
                    className="font-medium text-[#F39924] underline underline-offset-2 hover:opacity-90"
                  >
                    Terms and Conditions
                  </Link>
                </label>
              </div>

              {fieldError("terms")}

              {submitError && (
                <p role="alert" className="mt-4 flex items-start gap-2 rounded-xl border border-red-300 bg-red-50 px-3 py-2 text-xs font-medium text-red-700 dark:border-red-500/30 dark:bg-red-500/10 dark:text-red-300">
                  <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
                  {submitError}
                </p>
              )}

              {/* Submit CTA */}
              <button
                type="submit"
                disabled={status === "submitting"}
                className="mt-5 inline-flex gap-2 disabled:cursor-wait disabled:opacity-70 min-h-[46px] w-full cursor-pointer items-center justify-center rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] shadow-[0_12px_28px_-10px_rgba(243,153,36,0.45)] transition-colors duration-200 hover:bg-[#fbb454] active:scale-[0.99] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
              >
                {status === "submitting" ? (
                  <>
                    <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />
                    Sending your enquiry...
                  </>
                ) : copy.submitLabel}
              </button>
              </>
              )}
            </form>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
};

export default EnquiryWidget;
