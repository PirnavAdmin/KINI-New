import { useState } from "react";
import { motion, useReducedMotion } from "framer-motion";
import {
  BookOpen,
  Briefcase,
  Building2,
  CheckCircle2,
  Code2,
  Globe2,
  GraduationCap,
  Pencil,
  Sparkles,
  Users,
} from "lucide-react";
import hoodieKid from "@/assets/auth/kini-hoodie-kid.png";
const KiniBadgeLogo = "/kini-logo.png";
const KiniLogo = "/assets/new-logo-f.jpg.jpeg";

const EASE = [0.22, 1, 0.36, 1];

const WORKSPACE_NODES = [
  { label: "Mentor-Led Sessions", sub: "Structured live cohorts", icon: Users },
  { label: "Hands-On Projects", sub: "Applied industry workflows", icon: Code2 },
  { label: "Career Preparation", sub: "Portfolio & interview readiness", icon: Briefcase },
];

// Only the roles public sign-up offers (RegistrationForm ROLE_OPTIONS); institutes create the rest.
const ONBOARDING_ROLES = [
  { id: "Student", label: "Student", desc: "Skill tracks & internships", icon: GraduationCap },
  { id: "Organization", label: "Organization", desc: "Team & cohort training", icon: Building2 },
];

const orbitItems = [
  { Icon: BookOpen, className: "left-[4%] top-[12%] text-violet-200", delay: 0 },
  { Icon: GraduationCap, className: "right-[9%] top-[13%] text-cyan-300", delay: 0.5 },
  { Icon: Globe2, className: "right-[8%] top-[45%] text-indigo-300", delay: 1 },
  { Icon: Pencil, className: "right-[13%] bottom-[24%] text-amber-300", delay: 1.5 },
];

export default function AuthHero({ variant = "default", mode = "login", activeRole = "Student" }) {
  const reduceMotion = useReducedMotion();
  const [videoReady, setVideoReady] = useState(false);

  if (variant === "editorial") {
    const isRegister = mode === "register";
    return (
      <section className="relative flex h-full min-h-0 flex-col justify-between overflow-hidden bg-[#071A2B] p-8 text-white xl:p-10">
        <div className="relative z-10">
          <div className="inline-flex items-center rounded-xl bg-white px-3 py-1.5 shadow-sm">
            <img
              src={KiniBadgeLogo}
              alt="Kini Edx Hub"
              className="h-8 w-auto object-contain"
            />
          </div>
          <p className="mt-7 font-mono text-[11px] font-medium uppercase tracking-[0.18em] text-[#F39924]">
            Enterprise Learning Platform
          </p>
          <h2
            className="mt-2.5 max-w-sm font-display text-2xl font-bold leading-[1.15] tracking-tight text-white xl:text-3xl"
            style={{ textWrap: "balance" }}
          >
            {isRegister ? (
              <>
                Start building <span className="text-[#F39924]">job-ready skills.</span>
              </>
            ) : (
              <>
                Welcome back to your <span className="text-[#F39924]">learning workspace.</span>
              </>
            )}
          </h2>
          <p className="mt-3 max-w-sm text-sm leading-relaxed text-slate-300">
            Structured live cohorts, hands-on projects, and dedicated career support.
          </p>
        </div>

        {/* Distinct Lightweight Educational Visuals (Zero duplicate hoodie PNG / video) */}
        <div className="relative z-10 mt-8">
          {isRegister ? (
            <div className="rounded-2xl border border-white/10 bg-[#0F2E49]/90 p-5">
              <div className="flex items-center justify-between border-b border-white/10 pb-3">
                <span className="font-mono text-[11px] font-semibold uppercase tracking-[0.16em] text-[#F39924]">
                  Role Onboarding
                </span>
                <span className="font-mono text-[11px] text-slate-300">
                  Illustrative Guide
                </span>
              </div>

              <div className="mt-4 grid grid-cols-2 gap-2.5">
                {ONBOARDING_ROLES.map((roleItem, idx) => {
                  const Icon = roleItem.icon;
                  const isHighlighted = activeRole === roleItem.id;
                  return (
                    <motion.div
                      key={roleItem.id}
                      initial={reduceMotion ? false : { opacity: 0, y: 8 }}
                      animate={{ opacity: 1, y: 0 }}
                      transition={{
                        duration: 0.3,
                        delay: reduceMotion ? 0 : idx * 0.06,
                        ease: EASE,
                      }}
                      className={`rounded-xl border p-3 transition-colors duration-200 ${
                        isHighlighted
                          ? "border-[#F39924] bg-[#133B5D]"
                          : "border-white/10 bg-[#071A2B]/70"
                      }`}
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span
                          className={`flex h-8 w-8 items-center justify-center rounded-lg ${
                            isHighlighted
                              ? "bg-[#F39924] text-[#071A2B]"
                              : "bg-white/10 text-[#F39924]"
                          }`}
                        >
                          <Icon className="h-4 w-4" aria-hidden="true" />
                        </span>
                        {isHighlighted && (
                          <span className="font-mono text-[10px] font-semibold uppercase tracking-[0.12em] text-[#F39924]">
                            Selected
                          </span>
                        )}
                      </div>
                      <p className="mt-2.5 font-display text-xs font-bold text-white">
                        {roleItem.label}
                      </p>
                      <p className="mt-0.5 text-[11px] leading-snug text-slate-300">
                        {roleItem.desc}
                      </p>
                    </motion.div>
                  );
                })}
              </div>
            </div>
          ) : (
            <div className="rounded-2xl border border-white/10 bg-[#0F2E49]/90 p-5">
              <div className="flex items-center justify-between border-b border-white/10 pb-3">
                <span className="font-mono text-[11px] font-semibold uppercase tracking-[0.16em] text-[#F39924]">
                  Learning Workspace
                </span>
                <span className="font-mono text-[11px] text-slate-300">
                  Illustrative Overview
                </span>
              </div>

              <svg viewBox="0 0 320 28" fill="none" className="mt-3 w-full" aria-hidden="true">
                <line
                  x1="18"
                  y1="14"
                  x2="302"
                  y2="14"
                  stroke="rgba(255,255,255,0.14)"
                  strokeWidth="2"
                />
                <motion.line
                  x1="18"
                  y1="14"
                  x2="302"
                  y2="14"
                  stroke="#F39924"
                  strokeWidth="2"
                  strokeLinecap="round"
                  initial={reduceMotion ? false : { pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.75, ease: EASE }}
                />
                <circle cx="18" cy="14" r="4" fill="#F39924" />
                <circle cx="160" cy="14" r="4" fill="#F39924" />
                <circle cx="302" cy="14" r="4" fill="#F39924" />
              </svg>

              <ul className="mt-2 space-y-2.5">
                {WORKSPACE_NODES.map((node, idx) => {
                  const Icon = node.icon;
                  return (
                    <motion.li
                      key={node.label}
                      initial={reduceMotion ? false : { opacity: 0, x: -8 }}
                      animate={{ opacity: 1, x: 0 }}
                      transition={{
                        duration: 0.3,
                        delay: reduceMotion ? 0 : idx * 0.08,
                        ease: EASE,
                      }}
                      className="flex items-center justify-between gap-3 rounded-xl border border-white/10 bg-[#071A2B]/75 px-3.5 py-2.5"
                    >
                      <div className="flex items-center gap-3">
                        <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-[#0F2E49] text-[#F39924]">
                          <Icon className="h-4 w-4" aria-hidden="true" />
                        </span>
                        <div>
                          <p className="font-display text-xs font-bold text-white">
                            {node.label}
                          </p>
                          <p className="text-[11px] text-slate-300">{node.sub}</p>
                        </div>
                      </div>
                      <CheckCircle2 className="h-4 w-4 shrink-0 text-[#F39924]" aria-hidden="true" />
                    </motion.li>
                  );
                })}
              </ul>
            </div>
          )}
        </div>
      </section>
    );
  }

  return (
    <section className="relative h-full min-h-0 overflow-hidden bg-[radial-gradient(circle_at_52%_35%,#18277c_0%,#0b1553_43%,#070b35_100%)] text-white">
      <div className="absolute inset-0 opacity-50 [background-image:radial-gradient(circle_at_center,rgba(82,209,255,.8)_1px,transparent_1.5px)] [background-size:68px_68px]" />
      <div className="absolute -left-20 bottom-8 h-72 w-72 rounded-full bg-violet-600/25 blur-[80px]" />
      <div className="absolute right-4 top-20 h-64 w-64 rounded-full bg-blue-500/20 blur-[70px]" />

      <motion.div
        className="absolute left-[3%] top-[40%] h-[28%] w-[84%] rounded-[50%] border-[3px] border-blue-500/70 shadow-[0_0_18px_#2563eb,0_0_45px_rgba(37,99,235,.55)]"
        style={{ rotate: -11 }}
        animate={reduceMotion ? undefined : { rotate: [-11, -7, -11], scale: [1, 1.03, 1] }}
        transition={{ duration: 7, repeat: Infinity, ease: "easeInOut" }}
      />

      {orbitItems.map(({ Icon, className, delay }) => (
        <motion.div
          key={className}
          className={`absolute z-10 grid h-14 w-14 place-items-center rounded-2xl border border-blue-300/20 bg-indigo-500/15 shadow-[0_0_25px_rgba(56,189,248,.25)] backdrop-blur-sm ${className}`}
          animate={reduceMotion ? undefined : { y: [0, -10, 0], rotate: [-4, 5, -4] }}
          transition={{ duration: 4, repeat: Infinity, ease: "easeInOut", delay }}
        >
          <Icon size={29} strokeWidth={1.8} aria-hidden="true" />
        </motion.div>
      ))}

      {["left-[10%] top-[29%]", "right-[17%] top-[31%]", "left-[4%] top-[48%]"].map((position, i) => (
        <motion.span key={position} className={`absolute z-10 text-cyan-300 ${position}`} animate={reduceMotion ? undefined : { scale: [0.7, 1.25, 0.7], opacity: [0.45, 1, 0.45] }} transition={{ duration: 2.4, repeat: Infinity, delay: i * 0.45 }}>
          <Sparkles size={16} fill="currentColor" />
        </motion.span>
      ))}

      <motion.div
        className="absolute bottom-[4%] right-[10%] z-20 h-[84%] max-w-[82%]"
        initial={reduceMotion ? false : { x: -90, opacity: 0, scale: 0.92 }}
        animate={reduceMotion ? undefined : { x: 0, y: [0, -5, 0], opacity: 1, scale: 1 }}
        transition={{ x: { duration: 0.75, ease: "easeOut" }, opacity: { duration: 0.75 }, scale: { duration: 0.75 }, y: { duration: 4, repeat: Infinity, ease: "easeInOut" } }}
      >
        <img
          src={hoodieKid}
          alt="A cheerful young learner waving hello"
          className={`h-full w-auto object-contain object-bottom drop-shadow-[0_24px_30px_rgba(0,0,0,.42)] transition-opacity duration-200 ${videoReady ? "opacity-0" : "opacity-100"}`}
        />
        {!reduceMotion && (
          <video
            autoPlay
            muted
            loop
            playsInline
            disablePictureInPicture
            disableRemotePlayback
            controlsList="nodownload noplaybackrate noremoteplayback"
            preload="auto"
            aria-label="Young learner waving hello"
            onCanPlay={() => setVideoReady(true)}
            onError={() => setVideoReady(false)}
            className={`pointer-events-none absolute inset-0 h-full w-auto select-none object-contain object-bottom drop-shadow-[0_24px_30px_rgba(0,0,0,.42)] transition-opacity duration-200 ${videoReady ? "opacity-100" : "opacity-0"}`}
          >
            <source src="/assets/login-welcome.webm" type="video/webm" />
          </video>
        )}
      </motion.div>

      <motion.div
        className="absolute right-[4%] top-[32%] z-30 hidden rounded-xl border border-cyan-200/25 bg-indigo-400/15 px-3 py-2 text-right shadow-[0_0_18px_rgba(34,211,238,.16)] backdrop-blur-md xl:block"
        initial={{ opacity: 0, x: 12 }}
        animate={{ opacity: 1, x: 0 }}
        transition={{ delay: 0.8 }}
      >
        <p className="text-[8px] font-bold uppercase tracking-[0.18em] text-cyan-300">Hello!</p>
        <p className="mt-0.5 text-xs font-bold text-white">Welcome back 👋</p>
      </motion.div>

      <motion.div
        className="absolute bottom-[12%] left-[4%] z-30 max-w-[50%]"
        initial={reduceMotion ? false : { opacity: 0, x: -18 }}
        animate={{ opacity: 1, x: 0 }}
        transition={{ duration: 0.7, delay: 0.2 }}
      >
        <div className="pointer-events-none absolute -inset-x-8 -inset-y-5 -z-10 rounded-full bg-blue-500/15 blur-3xl" />
        <p className="text-[9px] font-bold uppercase tracking-[0.3em] text-blue-200/75 sm:text-[10px]">
          Welcome to
        </p>
        <div className="mt-2 flex items-center gap-3">
          <div className="brand-logo-viewport flex h-12 w-[150px] shrink-0 items-center justify-center sm:h-14 sm:w-[180px]" role="img" aria-label="Kini logo">
            <img
              src={KiniLogo}
              alt=""
              aria-hidden="true"
              className="brand-logo-image"
            />
          </div>
        </div>
        <p className="mt-2.5 text-xs font-semibold tracking-wide text-blue-100/90 sm:text-sm">
          Enterprise Learning Platform
        </p>

      </motion.div>

    </section>
  );
}
