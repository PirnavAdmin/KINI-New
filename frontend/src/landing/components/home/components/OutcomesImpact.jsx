import { useCallback, useEffect, useRef, useState } from "react";
import { motion, useReducedMotion } from "framer-motion";
import { ArrowLeft, ArrowRight, ArrowUpRight, Pause, Play, Quote, Star } from "lucide-react";
import { Link } from "react-router-dom";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { statData } from "../data/homeData";

// Original homepage alumni testimonials (preserved from Testimonials.jsx)
const ALUMNI_TESTIMONIALS = [
  {
    name: "Sravani Reddy",
    role: "Software Engineer",
    text: "This program completely transformed my career. I went from a non-IT background to landing a job at a top product company in just 6 months.",
    rating: 5,
  },
  {
    name: "Vamsi Krishna",
    role: "Full Stack Developer",
    text: "The live mentorship and project-based learning were game-changers. I built a portfolio that impressed recruiters and got me multiple offers.",
    rating: 5,
  },
  {
    name: "Keerthana Rao",
    role: "Data Analyst",
    text: "I was hesitant to start, but the structured curriculum and supportive community made all the difference. I'm now working as a data analyst at a leading firm.",
    rating: 4.9,
  },
  {
    name: "Naveen Kumar",
    role: "UI/UX Designer",
    text: "The hands-on projects and mock interviews prepared me so well that I aced my first interview. Truly a life-changing experience!",
    rating: 5,
  },
  {
    name: "Harika Varma",
    role: "Product Manager",
    text: "The career guidance and placement assistance were top-notch. I got a role as a product manager within a month of completing the program.",
    rating: 4.8,
  },
  {
    name: "Sai Kiran",
    role: "DevOps Engineer",
    text: "I was able to transition from support to a DevOps role thanks to the practical skills I learned. Highly recommended!",
    rating: 4.9,
  },
];

function AnimatedStat({ value, suffix }) {
  const shouldReduceMotion = useReducedMotion();

  return (
    <motion.span
      initial={shouldReduceMotion ? false : { opacity: 0.65, y: 6 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, amount: 0.2 }}
      transition={{ duration: 0.45, ease: [0.22, 1, 0.36, 1] }}
      className="inline-block tabular-nums"
    >
      {value.toLocaleString()}
      {suffix}
    </motion.span>
  );
}

const STORY_MS = 5000; // each testimonial stays this long
const STORY_TRANSITION_MS = 550;
const STORY_SHIFT_PX = 28;

export default function OutcomesImpact() {
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [activeIndex, setActiveIndex] = useState(0);
  const [prevIndex, setPrevIndex] = useState(null);
  const [direction, setDirection] = useState(1); // 1: next comes in from the right
  const [cycle, setCycle] = useState(0);
  // Autoplay is on unless paused; with reduced motion it starts paused (the play button turns it on).
  const [userPaused, setUserPaused] = useState(() =>
    typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches,
  );
  const [hovering, setHovering] = useState(false);
  const [focusInside, setFocusInside] = useState(false);
  const [inView, setInView] = useState(false);
  const tabRefs = useRef([]);
  const cardRef = useRef(null);
  const touchRef = useRef(null);
  const count = ALUMNI_TESTIMONIALS.length;
  const running = !userPaused && !hovering && !focusInside && inView;

  const goTo = useCallback((next, dir) => {
    const target = ((next % count) + count) % count;
    setActiveIndex((cur) => {
      if (cur !== target) setPrevIndex(cur);
      return target;
    });
    setDirection(dir ?? 1);
    setCycle((c) => c + 1); // restarts the 5 s timer and the dot's progress
  }, [count]);

  const handlePrev = () => goTo(activeIndex - 1, -1);
  const handleNext = useCallback(() => goTo(activeIndex + 1, 1), [goTo, activeIndex]);
  const select = (index) => goTo(index, index >= activeIndex ? 1 : -1);

  // One timeout at a time for the time left on the current testimonial; pausing keeps the time left.
  const remainingRef = useRef(STORY_MS);
  const nextRef = useRef(handleNext);
  useEffect(() => {
    nextRef.current = handleNext;
  }, [handleNext]);
  useEffect(() => {
    remainingRef.current = STORY_MS;
  }, [activeIndex, cycle]);
  useEffect(() => {
    if (!running) return undefined;
    const startedAt = performance.now();
    const timer = window.setTimeout(() => nextRef.current(), remainingRef.current);
    return () => {
      window.clearTimeout(timer);
      remainingRef.current = Math.max(0, remainingRef.current - (performance.now() - startedAt));
    };
  }, [running, activeIndex, cycle]);

  // Only while the card is on screen.
  useEffect(() => {
    const node = cardRef.current;
    if (!node || typeof IntersectionObserver === "undefined") {
      setInView(true);
      return undefined;
    }
    const observer = new IntersectionObserver(([entry]) => setInView(entry.isIntersecting), { threshold: 0.3 });
    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  const onTouchStart = (e) => {
    const t = e.touches[0];
    touchRef.current = { x: t.clientX, y: t.clientY };
  };
  const onTouchEnd = (e) => {
    const start = touchRef.current;
    touchRef.current = null;
    if (!start) return;
    const t = e.changedTouches[0];
    const dx = t.clientX - start.x;
    if (Math.abs(dx) < 50 || Math.abs(dx) < Math.abs(t.clientY - start.y) * 1.2) return;
    if (dx < 0) handleNext();
    else handlePrev();
  };

  // Slide-and-fade for one testimonial; every part of it (stars, quote, name, role) moves together.
  const slideStyle = (index) => {
    const active = index === activeIndex;
    const offset = active ? 0 : index === prevIndex ? -direction * STORY_SHIFT_PX : direction * STORY_SHIFT_PX;
    return {
      opacity: active ? 1 : 0,
      transform: shouldReduceMotion ? "none" : `translateX(${offset}px)`,
      transition: shouldReduceMotion
        ? "none"
        : `opacity ${STORY_TRANSITION_MS}ms cubic-bezier(0.22, 1, 0.36, 1), transform ${STORY_TRANSITION_MS}ms cubic-bezier(0.22, 1, 0.36, 1)`,
      pointerEvents: active ? "auto" : "none",
    };
  };

  return (
    <section
      aria-labelledby="outcomes-heading"
      className={`py-16 sm:py-20 transition-colors ${
        isDark ? "bg-[#0B2237] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        {/* Verified / Original Homepage Impact Metrics Strip */}
        <div
          className={`grid grid-cols-2 gap-6 rounded-2xl border p-6 sm:p-8 lg:grid-cols-4 ${
            isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"
          }`}
        >
          {statData.map((stat, idx) => (
            <div
              key={stat.label}
              className={`${
                idx > 0 ? "lg:border-l lg:pl-6" : ""
              } ${isDark ? "border-white/10" : "border-[#E2E8F0]"}`}
            >
              <p
                className={`font-display text-3xl font-bold tracking-tight sm:text-4xl ${
                  idx % 2 === 1
                    ? isDark
                      ? "text-[#F39924]"
                      : "text-[#B6630F]"
                    : isDark
                      ? "text-white"
                      : "text-[#133B5D]"
                }`}
              >
                <AnimatedStat value={stat.value} suffix={stat.suffix} />
              </p>
              <p className={`mt-1.5 text-xs font-medium sm:text-sm ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                {stat.label}
              </p>
            </div>
          ))}
        </div>

        {/* Editorial Alumni Spotlight + Outcomes Lead */}
        <div className="mt-12 grid grid-cols-1 items-center gap-10 lg:grid-cols-12">
          <div className="lg:col-span-5">
            <p
              className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              Success Stories &amp; Impact
            </p>
            <h2
              id="outcomes-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
              style={{ textWrap: "balance" }}
            >
              Trusted by learners{" "}
              <span className={isDark ? "text-[#F39924]" : "text-[#133B5D]"}>
                building real careers
              </span>
            </h2>
            <p className={`mt-3 text-base leading-relaxed ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
              Our track record speaks through learners who transitioned into engineering, analytics, and product roles through live mentorship and project work.
            </p>
            <div className="mt-6 flex flex-wrap gap-4">
              <Link
                to="/placements"
                className={`inline-flex items-center gap-1.5 text-sm font-semibold underline underline-offset-4 transition-colors ${
                  isDark ? "text-[#F39924] hover:text-[#fbb454]" : "text-[#133B5D] hover:text-[#B6630F]"
                }`}
              >
                <span>Explore placement assistance</span>
                <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
              </Link>
              <Link
                to="/internships"
                className={`inline-flex items-center gap-1.5 text-sm font-semibold underline underline-offset-4 transition-colors ${
                  isDark ? "text-slate-200 hover:text-white" : "text-[#475569] hover:text-[#0F172A]"
                }`}
              >
                <span>View internship tracks</span>
                <ArrowUpRight className="h-4 w-4" aria-hidden="true" />
              </Link>
            </div>
          </div>

          {/* Interactive Single-Quote Spotlight (replaces 6-card grid) */}
          <div className="lg:col-span-7">
            <style>{`@keyframes kini-story-progress { from { transform: scaleX(0); } to { transform: scaleX(1); } }`}</style>
            <div
              ref={cardRef}
              onMouseEnter={() => setHovering(true)}
              onMouseLeave={() => setHovering(false)}
              // Pause while a keyboard user is inside the card (mouse clicks on the arrows don't count).
              onFocus={(e) => setFocusInside(Boolean(e.target.matches?.(":focus-visible")))}
              onBlur={(e) => {
                if (!e.currentTarget.contains(e.relatedTarget)) setFocusInside(false);
              }}
              onTouchStart={onTouchStart}
              onTouchEnd={onTouchEnd}
              className={`overflow-hidden rounded-2xl border p-6 sm:p-8 ${
                isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white shadow-sm"
              }`}
            >
              <div className="flex items-center justify-between gap-4">
                <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#F39924]/15 text-[#F39924]">
                  <Quote className="h-5 w-5" aria-hidden="true" />
                </span>

                <div className="grid justify-items-end">
                  {ALUMNI_TESTIMONIALS.map((item, index) => (
                    <div
                      key={item.name}
                      className="col-start-1 row-start-1 flex items-center gap-1"
                      aria-label={`${item.rating} out of 5 stars`}
                      aria-hidden={index !== activeIndex}
                      style={slideStyle(index)}
                    >
                      {[0, 1, 2, 3, 4].map((star) => (
                        <Star
                          key={star}
                          className={`h-4 w-4 ${
                            star < Math.floor(item.rating)
                              ? "fill-[#F39924] text-[#F39924]"
                              : isDark
                                ? "text-white/20"
                                : "text-slate-300"
                          }`}
                          aria-hidden="true"
                        />
                      ))}
                      <span className={`ml-1.5 font-mono text-xs font-semibold ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                        {item.rating}
                      </span>
                    </div>
                  ))}
                </div>
              </div>

              <div
                id="alumni-story-panel"
                role="tabpanel"
                aria-labelledby={`alumni-tab-${activeIndex}`}
                className="mt-6 grid min-h-[120px]"
                aria-live={running ? "off" : "polite"}
              >
                {/* All testimonials share one grid cell: the card keeps the longest one's height, so nothing
                    below it moves when the text changes. */}
                {ALUMNI_TESTIMONIALS.map((item, index) => (
                  <blockquote
                    key={item.name}
                    className="col-start-1 row-start-1"
                    aria-hidden={index !== activeIndex}
                    inert={index !== activeIndex}
                    style={slideStyle(index)}
                  >
                    <p className="font-display text-lg font-medium leading-relaxed sm:text-xl">
                      &ldquo;{item.text}&rdquo;
                    </p>
                    <footer className="mt-5">
                      <p className="font-display text-sm font-bold">{item.name}</p>
                      <p className={`text-xs ${isDark ? "text-slate-300" : "text-[#475569]"}`}>{item.role}</p>
                    </footer>
                  </blockquote>
                ))}
              </div>

              {/* Alumni Controls */}
              <div
                className={`mt-6 flex flex-wrap items-center justify-between gap-4 border-t pt-5 ${
                  isDark ? "border-white/10" : "border-[#E2E8F0]"
                }`}
              >
                <div className="flex flex-wrap gap-1.5" role="tablist" aria-label="Select alumni story">
                  {ALUMNI_TESTIMONIALS.map((item, index) => {
                    const active = index === activeIndex;
                    return (
                      <button
                        key={item.name}
                        ref={(el) => {
                          tabRefs.current[index] = el;
                        }}
                        id={`alumni-tab-${index}`}
                        type="button"
                        role="tab"
                        aria-selected={active}
                        aria-controls="alumni-story-panel"
                        tabIndex={active ? 0 : -1}
                        aria-label={`Read story from ${item.name}`}
                        onClick={() => select(index)}
                        onKeyDown={(e) => {
                          let nextIndex = null;
                          if (e.key === "ArrowRight") nextIndex = (index + 1) % ALUMNI_TESTIMONIALS.length;
                          else if (e.key === "ArrowLeft") {
                            nextIndex = (index - 1 + ALUMNI_TESTIMONIALS.length) % ALUMNI_TESTIMONIALS.length;
                          } else if (e.key === "Home") nextIndex = 0;
                          else if (e.key === "End") nextIndex = ALUMNI_TESTIMONIALS.length - 1;

                          if (nextIndex !== null) {
                            e.preventDefault();
                            select(nextIndex);
                            tabRefs.current[nextIndex]?.focus();
                          }
                        }}
                        className={`relative h-2.5 overflow-hidden rounded-full transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                          active
                            ? "w-7 bg-[#F39924]/35"
                            : isDark
                              ? "w-2.5 bg-white/25 hover:bg-white/45"
                              : "w-2.5 bg-slate-300 hover:bg-slate-400"
                        }`}
                      >
                        {/* Time left on this testimonial (pauses with the carousel). */}
                        {active && (
                          <span
                            key={cycle}
                            aria-hidden="true"
                            className="absolute inset-0 origin-left rounded-full bg-[#F39924]"
                            style={{
                              animation: `kini-story-progress ${STORY_MS}ms linear forwards`,
                              animationPlayState: running ? "running" : "paused",
                            }}
                          />
                        )}
                      </button>
                    );
                  })}
                </div>

                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => setUserPaused((p) => !p)}
                    aria-label={userPaused ? "Play automatic testimonials" : "Pause automatic testimonials"}
                    className={`flex h-11 w-11 items-center justify-center rounded-full border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                      isDark
                        ? "border-white/15 bg-[#071A2B] text-white hover:border-white/35"
                        : "border-[#E2E8F0] bg-[#FAF9F6] text-[#133B5D] hover:border-[#133B5D]/40"
                    }`}
                  >
                    {userPaused ? <Play className="h-4 w-4" aria-hidden="true" /> : <Pause className="h-4 w-4" aria-hidden="true" />}
                  </button>
                  <button
                    type="button"
                    onClick={handlePrev}
                    aria-label="Previous testimonial"
                    className={`flex h-11 w-11 items-center justify-center rounded-full border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                      isDark
                        ? "border-white/15 bg-[#071A2B] text-white hover:border-white/35"
                        : "border-[#E2E8F0] bg-[#FAF9F6] text-[#133B5D] hover:border-[#133B5D]/40"
                    }`}
                  >
                    <ArrowLeft className="h-4 w-4" aria-hidden="true" />
                  </button>
                  <button
                    type="button"
                    onClick={handleNext}
                    aria-label="Next testimonial"
                    className={`flex h-11 w-11 items-center justify-center rounded-full border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                      isDark
                        ? "border-white/15 bg-[#071A2B] text-white hover:border-white/35"
                        : "border-[#E2E8F0] bg-[#FAF9F6] text-[#133B5D] hover:border-[#133B5D]/40"
                    }`}
                  >
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
