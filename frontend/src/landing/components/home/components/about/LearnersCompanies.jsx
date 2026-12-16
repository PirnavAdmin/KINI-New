import { useRef } from "react";
import { motion, useReducedMotion, useScroll, useTransform } from "framer-motion";
import { Eye, Target } from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

const COMMITMENTS = [
  {
    key: "mission",
    num: "01",
    icon: Target,
    label: "Our Mission",
    heading: "Turn Potential into Job-Ready Skills.",
    copy: "At Kini Edx Hub, we provide practical, industry-focused technology training through real-world projects, expert mentorship, and hands-on learning. We help students gain the skills and internship experience needed to become job-ready technology professionals.",
    tagline: "Learn. Build. Intern. Get Job-Ready.",
    image: "/our-mission.webp",
    alt: "Students collaborating and learning together at KINI",
  },
  {
    key: "vision",
    num: "02",
    icon: Eye,
    label: "Our Vision",
    heading: "Build the Next Generation of Tech Talent.",
    copy: "Our vision is to bridge the gap between education and industry by providing practical training, internships, career guidance, and placement assistance. We empower students to build strong technology skills and pursue successful careers in the IT industry.",
    tagline: "Learn Skills. Gain Experience. Build Your Career.",
    image: "/our-vision.webp",
    alt: "Technology innovation and future career readiness",
  },
];

const EASE = [0.22, 1, 0.36, 1];

function CommitmentRow({ item, idx, isDark, shouldReduceMotion }) {
  const rowRef = useRef(null);
  const { scrollYProgress } = useScroll({
    target: rowRef,
    offset: ["start end", "end start"],
  });
  const imageY = useTransform(
    scrollYProgress,
    [0, 1],
    shouldReduceMotion ? [0, 0] : [14, -14],
  );
  const Icon = item.icon;
  const imageFirst = idx % 2 === 0;

  return (
    <article
      ref={rowRef}
      className={`grid grid-cols-1 items-center gap-8 border-t pt-10 lg:grid-cols-12 lg:gap-12 lg:pt-12 ${
        isDark ? "border-white/10" : "border-[#E2E8F0]"
      }`}
    >
      {/* Asymmetric Image Mask Reveal + Subtle Parallax */}
      <div className={`lg:col-span-6 ${imageFirst ? "lg:order-1" : "lg:order-2"}`}>
        <motion.div
          initial={shouldReduceMotion ? false : { opacity: 0, clipPath: "inset(6% 0% 6% 0% round 16px)" }}
          whileInView={{ opacity: 1, clipPath: "inset(0% 0% 0% 0% round 16px)" }}
          viewport={{ once: true, amount: 0.2 }}
          transition={{ duration: 0.65, ease: EASE }}
          className={`overflow-hidden rounded-2xl border ${
            isDark ? "border-white/12 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white shadow-sm"
          }`}
        >
          <motion.img
            style={{ y: imageY }}
            src={item.image}
            alt={item.alt}
            loading="lazy"
            decoding="async"
            width={640}
            height={400}
            className="aspect-[16/10] w-full scale-[1.03] object-cover"
          />
        </motion.div>
      </div>

      {/* Editorial Copy Column */}
      <motion.div
        initial={shouldReduceMotion ? false : { opacity: 0, y: 16 }}
        whileInView={{ opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 0.2 }}
        transition={{ duration: 0.5, ease: EASE }}
        className={`lg:col-span-6 ${imageFirst ? "lg:order-2" : "lg:order-1"}`}
      >
        <div className="flex items-center gap-3">
          <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F39924]/15 text-[#F39924]">
            <Icon className="h-5 w-5" aria-hidden="true" />
          </span>
          <span
            className={`font-mono text-xs font-semibold uppercase tracking-[0.16em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            {item.num} &middot; {item.label}
          </span>
        </div>

        <h3 className="mt-4 font-display text-2xl font-bold tracking-tight sm:text-3xl lg:text-[2.1rem]">
          {item.heading}
        </h3>

        <p
          className={`mt-4 text-base leading-relaxed ${
            isDark ? "text-slate-300" : "text-[#475569]"
          }`}
        >
          {item.copy}
        </p>

        <div
          className={`mt-6 inline-flex items-center gap-2.5 rounded-full border px-4 py-2 font-mono text-xs font-semibold tracking-wide ${
            isDark
              ? "border-white/15 bg-[#0F2E49] text-[#F39924]"
              : "border-[#E2E8F0] bg-white text-[#133B5D]"
          }`}
        >
          <span className="h-1.5 w-1.5 rounded-full bg-[#F39924]" aria-hidden="true" />
          <span>{item.tagline}</span>
        </div>
      </motion.div>
    </article>
  );
}

export default function LearnersCompanies() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  return (
    <section
      aria-labelledby="mission-vision-heading"
      className={`py-16 transition-colors sm:py-20 ${
        isDark ? "bg-[#0B2237] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="max-w-2xl">
          <p
            className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            Mission &amp; Vision
          </p>
          <h2
            id="mission-vision-heading"
            className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
            style={{ textWrap: "balance" }}
          >
            Where ambition becomes{" "}
            <span className={isDark ? "text-[#F39924]" : "text-[#133B5D]"}>
              a lasting tech career
            </span>
          </h2>
        </div>

        <div className="mt-10 space-y-12">
          {COMMITMENTS.map((item, idx) => (
            <CommitmentRow
              key={item.key}
              item={item}
              idx={idx}
              isDark={isDark}
              shouldReduceMotion={shouldReduceMotion}
            />
          ))}
        </div>
      </div>
    </section>
  );
}
