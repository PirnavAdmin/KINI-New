import { motion, useReducedMotion } from "framer-motion";
import { FiStar, FiUsers, FiClock, FiBriefcase } from "react-icons/fi";
import { useThemeContext } from "@features/enrollment/enrollmentTheme";
import { BRAND } from "../theme";

const inr = new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 });

const t = (dark) => ({
  card: dark ? "#0F2E49" : "#FFFFFF",
  text: dark ? "#F8FAFC" : "#0F172A",
  textSecondary: dark ? "#CBD5E1" : "#475569",
  textDim: dark ? "#94A3B8" : "#64748B",
});

// Shows only what the course record carries (public courses API: name, level,
// duration, price, organization). Ratings, students and a strike-through price
// appear only when the course actually has them.
const CoursePreviewCard = ({ course }) => {
  const { isDark } = useThemeContext();
  const reduceMotion = useReducedMotion();
  const theme = t(isDark);
  const rating = Number(course.rating);
  const hasRating = Number.isFinite(rating) && rating > 0;
  const hasDiscount = Number(course.originalPrice) > Number(course.price);
  const initial = String(course.name || "K").trim().charAt(0).toUpperCase();

  return (
    <motion.section
      aria-label="Selected course"
      initial={reduceMotion ? false : { opacity: 0, y: 14 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.35, ease: [0.22, 1, 0.36, 1] }}
      className="overflow-hidden rounded-2xl border shadow-sm"
      style={{
        backgroundColor: theme.card,
        borderColor: isDark ? "rgba(255,255,255,0.1)" : "#E2E8F0",
      }}
    >
      <div className="flex flex-col sm:flex-row">
        {/* Course tile */}
        <div
          className="relative flex aspect-[16/9] w-full shrink-0 items-center justify-center overflow-hidden sm:aspect-auto sm:w-48"
          style={{ background: "linear-gradient(135deg, #071A2B 0%, #133B5D 100%)" }}
        >
          {course.thumbnail ? (
            <img src={course.thumbnail} alt="" className="h-full w-full object-cover" loading="lazy" />
          ) : (
            <span aria-hidden="true" className="font-display text-5xl font-bold text-white drop-shadow-sm">{initial}</span>
          )}
          <span
            className="absolute left-3 top-3 rounded-full px-3 py-1 font-mono text-[11px] font-semibold uppercase tracking-wider text-white backdrop-blur-sm"
            style={{ backgroundColor: "rgba(7,26,43,0.68)", border: "1px solid rgba(255,255,255,0.28)" }}
          >
            Course
          </span>
        </div>

        {/* Details */}
        <div className="min-w-0 flex-1 p-5 sm:p-6">
          <div className="flex flex-wrap items-start justify-between gap-x-3 gap-y-2">
            <h2 className="min-w-0 break-words text-xl font-bold leading-snug sm:text-2xl" style={{ fontFamily: "'Sora', sans-serif", color: theme.text }}>
              {course.name}
            </h2>
            {course.level && (
              <span
                className="shrink-0 rounded-full px-3 py-1 text-xs font-semibold"
                style={{ color: isDark ? "#BFDBFE" : BRAND.primary, backgroundColor: isDark ? "rgba(147,197,253,0.12)" : "#E8F1FA" }}
              >
                {course.level}
              </span>
            )}
          </div>

          {(hasRating || course.students != null) && (
            <div className="mt-2.5 flex flex-wrap items-center gap-4 text-sm" style={{ color: theme.textSecondary }}>
              {hasRating && (
                <span className="inline-flex items-center gap-1.5">
                  <FiStar aria-hidden="true" className="h-4 w-4 fill-amber-400 text-amber-400" />
                  <span className="font-mono font-semibold tabular-nums" style={{ color: theme.text }}>{rating.toFixed(1)}</span>
                  {course.reviewCount != null && <span className="tabular-nums" style={{ color: theme.textDim }}>({Number(course.reviewCount).toLocaleString("en-IN")})</span>}
                </span>
              )}
              {course.students != null && (
                <span className="inline-flex items-center gap-1.5 tabular-nums">
                  <FiUsers aria-hidden="true" className="h-4 w-4" />
                  {Number(course.students).toLocaleString("en-IN")} students
                </span>
              )}
            </div>
          )}

          <div className="mt-3 flex flex-wrap items-center gap-x-6 gap-y-2 text-sm" style={{ color: theme.textSecondary }}>
            {course.duration && (
              <span className="inline-flex items-center gap-2">
                <FiClock aria-hidden="true" className="h-4 w-4" style={{ color: isDark ? "#F39924" : BRAND.secondary }} />
                {course.duration}
              </span>
            )}
            {course.organizationName && (
              <span className="inline-flex items-center gap-2">
                <FiBriefcase aria-hidden="true" className="h-4 w-4" style={{ color: isDark ? "#F39924" : BRAND.secondary }} />
                Offered by {course.organizationName}
              </span>
            )}
          </div>

          <div className="mt-4 flex flex-wrap items-baseline gap-3 border-t pt-3.5" style={{ borderColor: isDark ? "rgba(255,255,255,0.08)" : "#F1F5F9" }}>
            <span className="font-mono text-2xl font-bold tabular-nums sm:text-3xl" style={{ color: theme.text }}>
              {inr.format(Number(course.price) || 0)}
            </span>
            {hasDiscount && (
              <span className="font-mono text-base tabular-nums line-through" style={{ color: theme.textDim }}>
                {inr.format(Number(course.originalPrice))}
              </span>
            )}
          </div>
        </div>
      </div>
    </motion.section>
  );
};

export default CoursePreviewCard;
