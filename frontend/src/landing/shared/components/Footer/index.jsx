import { useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { AnimatePresence, motion } from "framer-motion";
import { ArrowRight, Mail, MapPin, Phone } from "lucide-react";
import {
  FaFacebook,
  FaInstagram,
  FaThreads,
  FaLinkedin,
  FaYoutube,
  FaWhatsapp,
} from "react-icons/fa6";
import { ROUTES } from "@landing-shared/constants/routeConstants";
import { fadeUp, staggerContainer } from "@landing-shared/hooks/useScrollAnimation";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import kiniLogo from "../../../assets/kini-logo.png";

// ─── Brand gradient ──────────────────────────────────────────────────────────
const BRAND_GRADIENT = "linear-gradient(135deg, #133B5D 0%, #1F4A70 50%, #F39924 100%)";

// ─── Icon badge color — all footer icon badges (social + contact) share this ──
const ICON_ORANGE = "#F39924";

// ─── Email validation ────────────────────────────────────────────────────────
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// ─── Data ────────────────────────────────────────────────────────────────────

const quickLinks = [
  { label: "Home", to: ROUTES.PUBLIC.HOME },
  { label: "Courses", to: ROUTES.PUBLIC.UPSKILL_PROGRAM },
  { label: "About Us", to: ROUTES.PUBLIC.ABOUT },
  { label: "Contact", to: ROUTES.PUBLIC.CONTACT },
];

const highlightsLinks = [
  { label: "Corporate Training", to: "/corporate-training" },
  { label: "Internships", to: "/internships" },
  { label: "Placements", to: "/placements" },
];

const socialLinks = [
  { label: "Instagram", href: "https://www.instagram.com/kiniedxhub", icon: FaInstagram },
  { label: "Threads", href: "https://www.threads.net/@kiniedxhub", icon: FaThreads },
  { label: "LinkedIn", href: "https://www.linkedin.com/company/kiniedxhub", icon: FaLinkedin },
  { label: "Facebook", href: "https://www.facebook.com/", icon: FaFacebook },
  { label: "YouTube", href: "https://www.youtube.com/@KiniEdxHub", icon: FaYoutube },
  {
    label: "WhatsApp",
    href: "https://wa.me/9000198239?text=Hello! I'm interested in your programs.",
    icon: FaWhatsapp,
  },
];

const contactDetails = [
  { icon: Mail, label: "Email", value: "contact@kiniedx.com", href: "mailto:contact@kiniedx.com" },
  { icon: Phone, label: "Phone", value: "+91 90001 98239", href: "tel:+919000198239" },
  {
    icon: MapPin,
    label: "Address",
    lines: ["407, Capital Park Building", "Madhapur", "Hyderabad", "Telangana - 500081"],
  },
];

const bottomLinks = [
  { label: "Privacy Policy", to: "/privacy-policy" },
  { label: "Terms", to: "/terms-conditions" },
];

// ─── Sub-components ──────────────────────────────────────────────────────────

function FooterLink({ to, children, isDark }) {
  return (
    <Link
      to={to}
      className={`group relative inline-flex min-h-[36px] w-fit items-center py-1.5 text-sm transition-colors duration-300 sm:min-h-0 sm:py-0.5 ${
        isDark ? "text-white/55 hover:text-white" : "text-slate-600 hover:text-slate-900"
      }`}
    >
      {children}
      <span
        aria-hidden="true"
        className="absolute -bottom-0.5 left-0 h-px w-full origin-left scale-x-0 transition-transform duration-300 ease-out group-hover:scale-x-100"
        style={{ backgroundImage: BRAND_GRADIENT }}
      />
    </Link>
  );
}

function SocialIcon({ icon: Icon, label, href }) {
  return (
    <motion.a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      aria-label={label}
      whileHover={{ scale: 1.15, y: -3 }}
      whileTap={{ scale: 0.94 }}
      className="flex h-11 w-11 flex-shrink-0 items-center justify-center rounded-full text-white transition-shadow duration-300 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white/50 sm:h-9 sm:w-9"
      style={{
        backgroundColor: ICON_ORANGE,
        boxShadow: "0 6px 18px rgba(19,59,93,0.28)",
      }}
    >
      <Icon className="h-4 w-4" aria-hidden="true" />
    </motion.a>
  );
}

function ContactIconBadge({ icon: Icon }) {
  return (
    <span
      className="flex h-7 w-7 flex-shrink-0 items-center justify-center rounded-lg text-white"
      style={{
        backgroundColor: ICON_ORANGE,
        boxShadow: "0 4px 12px rgba(19,59,93,0.22)",
      }}
    >
      <Icon className="h-3.5 w-3.5" aria-hidden="true" />
    </span>
  );
}

// ─── Newsletter with email validation ────────────────────────────────────────

function FooterNewsletter() {
  const [email, setEmail] = useState("");
  const [subscribed, setSubscribed] = useState(false);
  const [pulseKey, setPulseKey] = useState(0);
  const [error, setError] = useState("");

  const handleChange = (e) => {
    const value = e.target.value;
    setEmail(value);
    if (error && EMAIL_REGEX.test(value)) {
      setError("");
    }
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    const trimmed = email.trim();
    if (!trimmed) {
      setError("Email is required");
      return;
    }
    if (!EMAIL_REGEX.test(trimmed)) {
      setError("Please enter a valid email address");
      return;
    }
    setError("");
    setSubscribed(true);
    setPulseKey((k) => k + 1);
    setEmail("");
    window.setTimeout(() => setSubscribed(false), 3000);
  };

  return (
    <div className="mt-3 border-t border-white/10 pt-3">
      <div className="flex flex-wrap items-baseline justify-between gap-x-2">
        <h3 className="text-xs font-semibold uppercase tracking-[0.14em] text-white">
          Stay Updated
        </h3>
        <span className="text-[11px] text-slate-400">20,000+ subscribers</span>
      </div>

      <form onSubmit={handleSubmit} className="mt-2 flex items-center gap-2" noValidate>
        <div className="min-w-0 flex-1">
          <label htmlFor="footer-email" className="sr-only">Email address</label>
          <input
            id="footer-email"
            type="email"
            required
            value={email}
            onChange={handleChange}
            placeholder="Enter your email"
            aria-invalid={!!error}
            aria-describedby={error ? "footer-email-error" : undefined}
            className={`min-h-[44px] w-full rounded-full border px-3.5 py-2 text-xs outline-none transition-colors ${
              error
                ? "border-red-400 bg-red-950/40 text-white placeholder:text-red-200/70"
                : "border-white/15 bg-white/[0.06] text-white placeholder:text-slate-400 focus:border-[#F39924]"
            }`}
          />
        </div>

        <motion.button
          type="submit"
          aria-label="Subscribe"
          whileHover={{ scale: 1.04 }}
          whileTap={{ scale: 0.96 }}
          className="group relative flex h-[44px] w-[44px] shrink-0 items-center justify-center rounded-full bg-[#F39924] text-[#071A2B] transition-colors duration-200 hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
        >
          <ArrowRight className="h-4 w-4 transition-transform duration-200 group-hover:translate-x-0.5" aria-hidden="true" />

          <AnimatePresence>
            {pulseKey > 0 && (
              <motion.span
                key={pulseKey}
                initial={{ scale: 0, opacity: 0.45 }}
                animate={{ scale: 2.2, opacity: 0 }}
                transition={{ duration: 0.6, ease: "easeOut" }}
                className="pointer-events-none absolute inset-0 rounded-full bg-white/25"
              />
            )}
          </AnimatePresence>
        </motion.button>
      </form>

      <AnimatePresence>
        {error && (
          <motion.p
            initial={{ opacity: 0, y: -4 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -4 }}
            id="footer-email-error"
            className="mt-1.5 text-[11px] font-medium text-red-400"
            role="alert"
          >
            {error}
          </motion.p>
        )}
      </AnimatePresence>

      <AnimatePresence>
        {subscribed && !error && (
          <motion.p
            initial={{ opacity: 0, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -6 }}
            role="status"
            className="mt-1.5 text-[11px] font-medium text-emerald-400"
          >
            ✓ Subscribed! Check your inbox for updates.
          </motion.p>
        )}
      </AnimatePresence>
      <p className="mt-1.5 text-[11px] text-slate-400">
        Course updates, career tips &amp; offers. No spam.
      </p>
    </div>
  );
}

// ─── Compact Footer (non-Home pages) ────────────────────────────────────────

function CompactFooter() {
  return (
    <footer className="relative border-t border-white/10 bg-[#071A2B] text-white">
      <div
        className="relative mx-auto grid max-w-[1400px] grid-cols-1 gap-6 px-4 py-6 sm:px-6 md:grid-cols-2 lg:grid-cols-[1.4fr_0.7fr_0.7fr_1.1fr] lg:gap-8 lg:px-8 lg:py-7"
      >
        {/* Column 1 – Brand + Compact Newsletter + Social */}
        <div>
          <Link
            to={ROUTES.PUBLIC.HOME}
            className="inline-flex items-center rounded-lg bg-white px-2.5 py-1 shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
          >
            <img src={kiniLogo} alt="Kini - Learn. Innovate. Lead." className="block h-7 w-auto object-contain" />
          </Link>
          <p className="mt-2.5 max-w-[300px] text-xs leading-relaxed text-slate-300">
            Empowering students with industry-ready skills, expert mentorship, and AI-powered learning experiences.
          </p>

          <FooterNewsletter isDark />

          <div className="mt-3 flex flex-wrap items-center gap-2">
            {socialLinks.map((s) => (
              <SocialIcon key={s.label} {...s} />
            ))}
          </div>
        </div>

        {/* Column 2 – Quick Links */}
        <div>
          <h3 className="font-mono text-[11px] font-semibold uppercase tracking-[0.2em] text-slate-400">
            Quick Links
          </h3>
          <nav className="mt-2.5 flex flex-col gap-0.5 sm:mt-3 sm:gap-1.5" aria-label="Quick links">
            {quickLinks.map((link) => (
              <FooterLink key={link.label} to={link.to} isDark>
                {link.label}
              </FooterLink>
            ))}
          </nav>
        </div>

        {/* Column 3 – Programs */}
        <div>
          <h3 className="font-mono text-[11px] font-semibold uppercase tracking-[0.2em] text-slate-400">
            Programs
          </h3>
          <nav className="mt-2.5 flex flex-col gap-0.5 sm:mt-3 sm:gap-1.5" aria-label="Programs links">
            {highlightsLinks.map((link) => (
              <FooterLink key={link.label} to={link.to} isDark>
                {link.label}
              </FooterLink>
            ))}
          </nav>
        </div>

        {/* Column 4 – Contact */}
        <div>
          <h3 className="font-mono text-[11px] font-semibold uppercase tracking-[0.2em] text-slate-400">
            Contact
          </h3>
          <ul className="mt-3 flex flex-col gap-2">
            {contactDetails.map(({ icon: Icon, label, value, href, lines }) => (
              <li key={label} className={`flex gap-2.5 ${href ? "items-center sm:items-start" : "items-start"}`}>
                <ContactIconBadge icon={Icon} />
                <div className="text-xs text-slate-300">
                  {href ? (
                    <a href={href} className="inline-flex min-h-[36px] items-center transition-colors hover:text-white sm:min-h-0">
                      {value}
                    </a>
                  ) : (
                    <p className="leading-relaxed">
                      {lines.map((line, i) => (
                        <span key={line}>
                          {line}
                          {i < lines.length - 1 && <br />}
                        </span>
                      ))}
                    </p>
                  )}
                </div>
              </li>
            ))}
          </ul>
        </div>
      </div>

      {/* Bottom bar with safe clearance for SupportDock on mobile/tablet/laptop */}
      <div className="relative border-t border-white/10">
        <div className="mx-auto flex max-w-[1400px] flex-col items-center gap-2 px-4 pt-3 pb-20 text-center sm:flex-row sm:justify-between sm:px-6 sm:pb-20 sm:text-left lg:px-8 xl:pb-4 xl:pr-20">
          <p className="text-xs text-slate-400">
            &copy; {new Date().getFullYear()} KiniEdXHub. All Rights Reserved.
          </p>
          <div className="flex items-center gap-5">
            {bottomLinks.map((link) => (
              <Link
                key={link.label}
                to={link.to}
                className="inline-flex min-h-[44px] items-center px-1 text-xs text-slate-400 transition-colors duration-200 hover:text-white sm:min-h-0"
              >
                {link.label}
              </Link>
            ))}
          </div>
        </div>
      </div>
    </footer>
  );
}

// ─── Home Footer (original layout) ──────────────────────────────────────────

function HomeFooter({ isDark }) {
  return (
    <footer
      className={`relative overflow-hidden transition-colors duration-500 ${
        isDark
          ? "bg-app-dark-gradient text-white"
          : "bg-[#F8FBFD] text-slate-900 border-t border-[#DCE7EF]"
      }`}
    >
      {/* Top accent bar */}
      <div aria-hidden="true" className="h-[3px] w-full" style={{ backgroundImage: BRAND_GRADIENT }} />

      {/* Ambient glow */}
      <div
        aria-hidden="true"
        className={`pointer-events-none absolute -top-32 left-1/2 h-72 w-[720px] -translate-x-1/2 rounded-full blur-[140px] ${
          isDark ? "bg-primary-500/10" : "bg-primary-500/5"
        }`}
      />

      {/* Main grid */}
      <motion.div
        variants={staggerContainer}
        initial="hidden"
        whileInView="visible"
        viewport={{ once: false, amount: 0.15 }}
        className="relative mx-auto grid max-w-7xl gap-12 px-4 py-16 sm:px-6 md:py-20 lg:grid-cols-[1.4fr_1fr_1.3fr] lg:gap-10 lg:px-8"
      >
        {/* Column 1 – Brand */}
        <motion.div variants={fadeUp}>
          <Link to={ROUTES.PUBLIC.HOME} className="inline-block">
            <img src={kiniLogo} alt="Kini - Learn. Innovate. Lead." className="block h-14 w-auto object-contain object-left sm:h-16" />
          </Link>
          <p className={`mt-4 max-w-xs text-sm leading-relaxed ${isDark ? "text-white/50" : "text-slate-600"}`}>
            Empowering students with industry-ready skills, expert mentorship, and AI-powered learning experiences.
          </p>
          <div className="mt-6 flex flex-wrap items-center gap-2.5">
            {socialLinks.map((s) => (
              <SocialIcon key={s.label} {...s} />
            ))}
          </div>
        </motion.div>

        {/* Column 2 – Quick Links */}
        <motion.div variants={fadeUp}>
          <h3 className={`text-xs font-bold uppercase tracking-[0.2em] ${isDark ? "text-white/40" : "text-slate-400"}`}>
            Quick Links
          </h3>
          <nav className="mt-4 flex flex-col gap-3" aria-label="Quick links">
            {quickLinks.map((link) => (
              <FooterLink key={link.label} to={link.to} isDark={isDark}>
                {link.label}
              </FooterLink>
            ))}
          </nav>
        </motion.div>

        {/* Column 3 – Contact */}
        <motion.div variants={fadeUp}>
          <h3 className={`text-xs font-bold uppercase tracking-[0.2em] ${isDark ? "text-white/40" : "text-slate-400"}`}>
            Contact Information
          </h3>
          <ul className="mt-4 flex flex-col gap-4">
            {contactDetails.map(({ icon: Icon, label, value, href, lines }) => (
              <li key={label} className="flex items-start gap-3">
                <ContactIconBadge icon={Icon} />
                <div className={`text-sm ${isDark ? "text-white/55" : "text-slate-600"}`}>
                  <p className={`text-xs font-semibold uppercase tracking-wide ${isDark ? "text-white/35" : "text-slate-400"}`}>
                    {label}
                  </p>
                  {href ? (
                    <a href={href} className={`mt-0.5 block transition-colors ${isDark ? "hover:text-white" : "hover:text-slate-900"}`}>
                      {value}
                    </a>
                  ) : (
                    <p className="mt-0.5 leading-relaxed">
                      {lines.map((line, i) => (
                        <span key={line}>{line}{i < lines.length - 1 && <br />}</span>
                      ))}
                    </p>
                  )}
                </div>
              </li>
            ))}
          </ul>
        </motion.div>
      </motion.div>

      {/* Newsletter strip */}
      <div className={`relative border-t ${isDark ? "border-white/10" : "border-slate-200"}`}>
        <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
          <FooterNewsletter isDark={isDark} />
        </div>
      </div>

      {/* Bottom bar */}
      <div className={`relative border-t ${isDark ? "border-white/10" : "border-slate-200"}`}>
        <div className="mx-auto flex max-w-7xl flex-col items-center gap-3 px-4 py-6 text-center sm:flex-row sm:justify-between sm:px-6 sm:text-left lg:px-8">
          <p className={`text-xs ${isDark ? "text-white/40" : "text-slate-400"}`}>
            &copy; {new Date().getFullYear()} KiniEdXHub. All Rights Reserved.
          </p>
          <div className="flex items-center gap-5">
            {bottomLinks.map((link) => (
              <Link
                key={link.label}
                to={link.to}
                className={`text-xs transition-colors duration-300 ${
                  isDark ? "text-white/40 hover:text-white" : "text-slate-400 hover:text-slate-900"
                }`}
              >
                {link.label}
              </Link>
            ))}
          </div>
        </div>
      </div>
    </footer>
  );
}

// ─── Footer ──────────────────────────────────────────────────────────────────

export default function Footer({ compact }) {
  const { isDark } = useThemeContext();
  const location = useLocation();
  const isHome = location.pathname === "/" || location.pathname === "";
  const compactMode = compact !== undefined ? compact : !isHome;

  return compactMode ? <CompactFooter isDark={isDark} /> : <HomeFooter isDark={isDark} />;
}