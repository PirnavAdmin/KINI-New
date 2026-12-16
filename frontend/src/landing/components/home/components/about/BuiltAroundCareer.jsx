import { useState } from "react";
import { motion, useReducedMotion } from "framer-motion";
import {
  Award,
  Briefcase,
  Code2,
  Layers,
  MessageCircle,
  Video,
} from "lucide-react";

const FEATURES = [
  {
    id: "live-mentor",
    icon: Video,
    tag: "Pillar 01",
    title: "Live Mentor-led Learning",
    description:
      "Interactive sessions led by practitioners who break down real concepts and answer questions live.",
    span: "lg:col-span-6",
    featured: true,
    meta: "Real-time doubt resolution",
  },
  {
    id: "curriculum",
    icon: Layers,
    tag: "Pillar 02",
    title: "Career-focused Curriculum",
    description:
      "Structured paths aligned with practical industry skills rather than disconnected theory.",
    span: "lg:col-span-3",
    featured: false,
  },
  {
    id: "projects",
    icon: Code2,
    tag: "Pillar 03",
    title: "Hands-on Real Projects",
    description:
      "Build working implementations and applied assignments that demonstrate true capability.",
    span: "lg:col-span-3",
    featured: false,
  },
  {
    id: "guidance",
    icon: MessageCircle,
    tag: "Pillar 04",
    title: "Personalized Mentor Guidance",
    description:
      "Continuous feedback and checkpoint reviews tailored to each learner's progress.",
    span: "lg:col-span-4",
    featured: false,
  },
  {
    id: "prep",
    icon: Briefcase,
    tag: "Pillar 05",
    title: "Career Preparation",
    description:
      "Mock interviews, resume refinement and structured readiness for technical hiring.",
    span: "lg:col-span-4",
    featured: false,
  },
  {
    id: "portfolio",
    icon: Award,
    tag: "Pillar 06",
    title: "Portfolio & Skill Validation",
    description:
      "Graduate with verifiable projects and documented proof of what you can build.",
    span: "lg:col-span-4",
    featured: false,
  },
];

const EASE = [0.22, 1, 0.36, 1];

export default function BuiltAroundCareer() {
  const shouldReduceMotion = useReducedMotion();
  const [hoveredId, setHoveredId] = useState("live-mentor");

  return (
    <section
      aria-labelledby="about-career-pillars-heading"
      className="border-y border-white/10 bg-[#071A2B] text-white"
    >
      <div className="mx-auto max-w-[1400px] px-4 py-16 sm:px-6 sm:py-24 lg:px-8">
        {/* Header */}
        <div className="grid gap-6 lg:grid-cols-12 lg:items-end">
          <div className="lg:col-span-7">
            <p className="font-mono text-xs font-semibold uppercase tracking-[0.2em] text-[#F39924]">
              Built Around Your Career
            </p>
            <h2
              id="about-career-pillars-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl lg:text-[2.65rem] lg:leading-[1.12]"
            >
              Everything designed to turn{" "}
              <span className="text-[#F39924]">effort into readiness.</span>
            </h2>
          </div>

          <div className="lg:col-span-5 lg:text-right">
            <p className="text-sm leading-relaxed text-slate-300 sm:text-base">
              Six connected pillars that support every stage from first concept to
              confident placement.
            </p>
          </div>
        </div>

        {/* Asymmetric Editorial Bento Grid */}
        <div className="mt-12 grid gap-4 sm:grid-cols-2 lg:grid-cols-12 lg:gap-5">
          {FEATURES.map((feature, idx) => {
            const Icon = feature.icon;
            const isHovered = hoveredId === feature.id;

            return (
              <motion.article
                key={feature.id}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 16 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, amount: 0.2 }}
                transition={{
                  duration: 0.45,
                  delay: shouldReduceMotion ? 0 : idx * 0.06,
                  ease: EASE,
                }}
                onMouseEnter={() => setHoveredId(feature.id)}
                className={`group relative flex flex-col justify-between overflow-hidden rounded-2xl border p-6 transition-all duration-300 sm:p-7 ${
                  feature.span
                } ${
                  feature.featured ? "sm:col-span-2" : ""
                } ${
                  isHovered
                    ? "border-[#F39924]/55 bg-[#0F2E49] shadow-[0_18px_42px_rgba(0,0,0,0.3)]"
                    : "border-white/10 bg-[#0B2237]/90 hover:border-white/25"
                }`}
              >
                <div>
                  <div className="flex items-center justify-between gap-3">
                    <span
                      className={`flex h-11 w-11 items-center justify-center rounded-xl transition-colors duration-300 ${
                        isHovered
                          ? "bg-[#F39924] text-[#071A2B]"
                          : "bg-white/5 text-[#F39924]"
                      }`}
                    >
                      <Icon className="h-5 w-5" aria-hidden="true" />
                    </span>
                    <span className="font-mono text-[11px] uppercase tracking-[0.16em] text-slate-400">
                      {feature.tag}
                    </span>
                  </div>

                  <h3 className="mt-5 font-display text-lg font-bold tracking-tight text-white sm:text-xl">
                    {feature.title}
                  </h3>
                  <p className="mt-2.5 text-sm leading-relaxed text-slate-300">
                    {feature.description}
                  </p>
                </div>

                {feature.featured && (
                  <div className="mt-6 flex flex-wrap items-center justify-between gap-3 border-t border-white/10 pt-4">
                    <div className="inline-flex items-center gap-2 text-xs font-medium text-slate-200">
                      <span
                        className={`h-2 w-2 rounded-full bg-[#F39924] ${
                          shouldReduceMotion ? "" : "animate-pulse"
                        }`}
                        aria-hidden="true"
                      />
                      <span>{feature.meta}</span>
                    </div>
                    <span className="font-mono text-[11px] uppercase tracking-[0.14em] text-[#F39924]">
                      Core Foundation
                    </span>
                  </div>
                )}
              </motion.article>
            );
          })}
        </div>
      </div>
    </section>
  );
}
