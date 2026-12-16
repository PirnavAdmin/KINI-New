import { useEffect, useMemo, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  AlertCircle,
  ArrowRight,
  Clock,
  RotateCcw,
  Search,
  Tag,
  X,
} from "lucide-react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { ROUTES } from "@shared/constants/routeConstants";
import { writeEnrollmentDraft } from "@features/enrollment/utils/enrollmentDraft";
import {
  courseCatalogErrorMessage,
  getPublicCourses,
  mapPublicCourse,
  writeCachedPublicProgram,
} from "@landing-shared/services/courseCatalogService";

const ALL_PAGE_SIZE = 100;
const SEARCH_DEBOUNCE_MS = 350;

const toCard = (course, index) => mapPublicCourse(course, index);

function CoursePosterMedia({ course }) {
  const [failed, setFailed] = useState(null);
  const showPoster = course.poster && failed !== course.poster;
  return (
    <div
      className={`relative h-40 w-full shrink-0 overflow-hidden ${
        showPoster ? "bg-[#0F2E49]/10" : `bg-gradient-to-br ${course.gradient}`
      }`}
    >
      {showPoster ? (
        <img
          src={course.poster}
          alt={`${course.title} course poster`}
          loading="lazy"
          decoding="async"
          width={400}
          height={160}
          onError={() => setFailed(course.poster)}
          className="h-full w-full object-cover"
        />
      ) : (
        <div className="flex h-full w-full items-center justify-center" aria-hidden="true">
          <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-white/15 font-display text-2xl font-bold text-white ring-1 ring-white/25">
            {course.letter}
          </div>
        </div>
      )}
      {course.level && (
        <span className="absolute right-3 top-3 rounded-full bg-white/95 px-3 py-1 font-mono text-[11px] font-semibold text-[#0F172A] shadow-sm">
          {course.level}
        </span>
      )}
    </div>
  );
}

function CourseCard({ course, isDark }) {
  const navigate = useNavigate();

  const enroll = () => {
    writeEnrollmentDraft({
      course: course.enrollment,
      organizationId: course.enrollment.organizationId,
      step: "landing",
    });
    navigate(`${ROUTES.PUBLIC.ENROLLMENT}?courseId=${encodeURIComponent(course.id)}`);
  };

  return (
    <article
      className={`flex h-full flex-col overflow-hidden rounded-2xl border transition-all duration-200 ${
        isDark
          ? "border-white/10 bg-[#0F2E49] text-white hover:border-white/25"
          : "border-[#E2E8F0] bg-white text-[#0F172A] hover:border-[#133B5D]/30 hover:shadow-md"
      }`}
    >
      <CoursePosterMedia course={course} />

      <div className="flex flex-1 flex-col p-5">
        {course.category && (
          <p
            className={`mb-1.5 font-mono text-[11px] font-medium uppercase tracking-[0.14em] ${
              isDark ? "text-[#F39924]" : "text-[#B6630F]"
            }`}
          >
            {course.category}
          </p>
        )}
        <div className="flex items-start justify-between gap-2">
          <h3 className="line-clamp-2 font-display text-lg font-semibold leading-snug">
            {course.title}
          </h3>
        </div>

        <p
          className={`mt-2 line-clamp-2 text-sm leading-relaxed ${
            isDark ? "text-slate-300" : "text-[#475569]"
          }`}
        >
          {course.desc}
        </p>

        <div
          className={`mt-4 flex flex-wrap gap-3 font-mono text-xs ${
            isDark ? "text-slate-300" : "text-[#475569]"
          }`}
        >
          <span className="inline-flex items-center gap-1.5">
            <Clock className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
            {course.duration}
          </span>
          <span className="inline-flex items-center gap-1.5">
            <Tag className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
            {course.price}
          </span>
        </div>

        {course.organizationName && (
          <p className={`mt-2 text-xs ${isDark ? "text-slate-400" : "text-[#64748B]"}`}>
            Offered by {course.organizationName}
          </p>
        )}

        <div
          className={`mt-auto flex items-center justify-between gap-3 border-t pt-4 ${
            isDark ? "border-white/10" : "border-[#E2E8F0]"
          }`}
        >
          <Link
            to={`/programs/${encodeURIComponent(course.id)}`}
            state={{ course }}
            onClick={() => writeCachedPublicProgram(course)}
            className={`inline-flex min-h-[44px] sm:min-h-[36px] items-center gap-1 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] rounded-md ${
              isDark ? "text-slate-300 hover:text-white" : "text-[#133B5D] hover:text-[#B6630F]"
            }`}
          >
            <span>See details</span>
            <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
          </Link>

          <button
            type="button"
            onClick={enroll}
            className="inline-flex min-h-[44px] sm:min-h-[38px] items-center gap-1.5 rounded-full bg-[#F39924] px-4 py-2 text-xs font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
          >
            <span>Enroll Now</span>
            <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
          </button>
        </div>
      </div>
    </article>
  );
}

function CourseCardSkeleton({ isDark }) {
  const bar = isDark ? "bg-white/10" : "bg-slate-200";
  return (
    <div
      className={`h-[360px] w-full animate-pulse overflow-hidden rounded-2xl border ${
        isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"
      }`}
    >
      <div className={`h-40 w-full ${bar}`} />
      <div className="p-5">
        <div className={`h-5 w-3/4 rounded ${bar}`} />
        <div className={`mt-3 h-4 w-full rounded ${bar}`} />
        <div className={`mt-2 h-4 w-2/3 rounded ${bar}`} />
        <div className={`mt-6 h-8 w-1/2 rounded-full ${bar}`} />
      </div>
    </div>
  );
}

async function loadCourses({ search, limit, signal }) {
  if (limit) {
    const result = await getPublicCourses({ search, page: 1, pageSize: limit, signal });
    return result.courses.slice(0, limit);
  }
  const first = await getPublicCourses({ search, page: 1, pageSize: ALL_PAGE_SIZE, signal });
  const courses = [...first.courses];
  for (let page = 2; page <= first.totalPages; page += 1) {
    const next = await getPublicCourses({ search, page, pageSize: ALL_PAGE_SIZE, signal });
    courses.push(...next.courses);
  }
  return courses;
}

export default function FeaturedCourses({
  limit,
  eyebrow = "Live Program Explorer",
  showResultCount = false,
  variant = "default",
  onOpenModal = null,
}) {
  const isProgramsVariant = variant === "programs";
  const isCoursesVariant = variant === "courses";
  const isInteractiveVariant = isProgramsVariant || isCoursesVariant;
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();
  const [search, setSearch] = useState("");
  const [selectedCategory, setSelectedCategory] = useState("All");
  const [selectedOfflineTrack, setSelectedOfflineTrack] = useState(null);
  const [visibleCount, setVisibleCount] = useState(4);
  const [reloadKey, setReloadKey] = useState(0);
  const [courses, setCourses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    const controller = new AbortController();
    const timer = window.setTimeout(
      async () => {
        setLoading(true);
        setError("");
        try {
          const rows = await loadCourses({ search, limit, signal: controller.signal });
          setCourses(rows.map(toCard));
        } catch (requestError) {
          if (controller.signal.aborted) return;
          const { config, response } = requestError ?? {};
          console.error("Failed to load public courses", {
            status: response?.status,
            url: config ? `${config.baseURL || window.location.origin}${config.url}` : undefined,
            params: config?.params,
            ngrokError: response?.headers?.["ngrok-error-code"],
            error: requestError,
          });
          setCourses([]);
          setError(courseCatalogErrorMessage(requestError));
        } finally {
          if (!controller.signal.aborted) setLoading(false);
        }
      },
      search ? SEARCH_DEBOUNCE_MS : 0,
    );
    return () => {
      window.clearTimeout(timer);
      controller.abort();
    };
  }, [search, reloadKey, limit]);

  const categories = useMemo(() => {
    const unique = new Set(courses.map((c) => c.category).filter(Boolean));
    return ["All", ...unique];
  }, [courses]);

  const filteredCourses = useMemo(() => {
    if (selectedCategory === "All") return courses;
    return courses.filter((c) => c.category === selectedCategory);
  }, [courses, selectedCategory]);

  const clearFilters = () => {
    setSearch("");
    setSelectedCategory("All");
    setVisibleCount(4);
  };

  const displayedCourses = isCoursesVariant
    ? filteredCourses.slice(0, visibleCount)
    : filteredCourses;

  return (
    <section
      id={isCoursesVariant ? "course-explorer" : "programs-explorer"}
      aria-labelledby="programs-explorer-heading"
      className={`scroll-mt-20 py-16 sm:py-20 transition-colors ${
        isDark ? "bg-[#0B2237] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col gap-6 md:flex-row md:items-end md:justify-between">
          <div className="max-w-2xl">
            <p
              className={`font-mono text-xs font-medium uppercase tracking-[0.18em] ${
                isDark ? "text-[#F39924]" : "text-[#B6630F]"
              }`}
            >
              {eyebrow}
            </p>
            <h2
              id="programs-explorer-heading"
              className="mt-3 font-display text-3xl font-bold tracking-tight sm:text-4xl"
              style={{ textWrap: "balance" }}
            >
              {isCoursesVariant ? (
                <>
                  Find the right course for{" "}
                  <span className={isDark ? "text-[#F39924]" : "text-[#133B5D]"}>your goal.</span>
                </>
              ) : (
                <>
                  Programs Built Around{" "}
                  <span className={isDark ? "text-[#F39924]" : "text-[#133B5D]"}>Outcomes</span>
                </>
              )}
            </h2>
            <p className={`mt-2.5 text-base ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
              {isCoursesVariant
                ? "Search live mentor-led cohorts, compare durations and fees, and enroll directly."
                : "Explore live cohort programs currently open for enrollment through KINI partner organizations."}
            </p>
          </div>

          {/* Search Input */}
          <div className="w-full md:max-w-xs">
            <label htmlFor="course-search" className="sr-only">
              {isCoursesVariant ? "Search courses" : "Search programs"}
            </label>
            <div
              className={`flex items-center gap-2 rounded-full border px-4 py-2.5 transition-colors focus-within:ring-2 focus-within:ring-[#F39924]/50 ${
                isDark
                  ? "border-white/15 bg-[#071A2B] text-white"
                  : "border-[#E2E8F0] bg-white text-[#0F172A] shadow-sm"
              }`}
            >
              <Search
                className={`h-4 w-4 shrink-0 ${isDark ? "text-slate-400" : "text-slate-500"}`}
                aria-hidden="true"
              />
              <input
                id="course-search"
                type="text"
                value={search}
                onChange={(e) => {
                  setSearch(e.target.value);
                  setVisibleCount(4);
                }}
                placeholder={isCoursesVariant ? "Search courses..." : "Search programs..."}
                className="min-w-0 w-full border-0! bg-transparent text-sm outline-none! shadow-none! ring-0!"
              />
              {search && (
                <button
                  type="button"
                  onClick={() => setSearch("")}
                  aria-label="Clear search"
                  className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full hover:bg-slate-500/15"
                >
                  <X className="h-3.5 w-3.5" aria-hidden="true" />
                </button>
              )}
            </div>
          </div>
        </div>

        {/* Category Filter Pills (shown when live courses load) */}
        {!loading && !error && (categories.length > 1 || (showResultCount && courses.length > 0)) && (
          <div
            className="mt-6 flex flex-wrap items-center justify-between gap-3"
          >
            {categories.length > 1 ? (
              <div
                className="flex flex-wrap items-center gap-2"
                role="group"
                aria-label="Filter programs by category"
              >
                {categories.map((cat) => {
                  const active = cat === selectedCategory;
                  return (
                    <button
                      key={cat}
                      type="button"
                      onClick={() => {
                        setSelectedCategory(cat);
                        setVisibleCount(4);
                      }}
                      aria-pressed={active}
                      className={`relative min-h-[44px] sm:min-h-[36px] rounded-full border px-4 py-1.5 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                        active
                          ? isInteractiveVariant
                            ? "border-[#133B5D] text-white"
                            : "border-[#133B5D] bg-[#133B5D] text-white"
                          : isDark
                            ? "border-white/15 bg-white/[0.04] text-slate-300 hover:border-white/30"
                            : "border-[#E2E8F0] bg-white text-[#475569] hover:border-[#133B5D]/40 hover:text-[#0F172A]"
                      }`}
                    >
                      {isInteractiveVariant && active && (
                        <motion.span
                          layoutId={shouldReduceMotion ? undefined : `${variant}-cat-pill`}
                          transition={{ type: "spring", stiffness: 360, damping: 30 }}
                          className="absolute inset-0 rounded-full bg-[#133B5D]"
                          aria-hidden="true"
                        />
                      )}
                      <span className="relative z-10">{cat}</span>
                    </button>
                  );
                })}
                {(search || selectedCategory !== "All") && (
                  <button
                    type="button"
                    onClick={clearFilters}
                    className={`ml-1 min-h-[44px] sm:min-h-[34px] px-2 text-xs font-semibold underline underline-offset-4 ${
                      isDark ? "text-[#F39924]" : "text-[#B6630F]"
                    }`}
                  >
                    Clear filters
                  </button>
                )}
              </div>
            ) : (
              <div />
            )}

            {showResultCount && courses.length > 0 && (
              <p
                className={`font-mono text-xs ${
                  isDark ? "text-slate-400" : "text-[#475569]"
                }`}
              >
                {filteredCourses.length} {filteredCourses.length === 1 ? "program" : "programs"}
              </p>
            )}
          </div>
        )}

        {/* Results Region */}
        <div className="mt-8" aria-live="polite" aria-busy={loading}>
          {loading ? (
            <div role="status" className="grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-3">
              {Array.from({ length: limit ? Math.min(limit, 6) : 3 }).map((_, index) => (
                <CourseCardSkeleton key={index} isDark={isDark} />
              ))}
              <span className="sr-only">Loading programs...</span>
            </div>
          ) : error ? (
            <div
              className={`rounded-2xl border p-8 text-center ${
                isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"
              }`}
            >
              <AlertCircle className="mx-auto h-7 w-7 text-[#F39924]" aria-hidden="true" />
              <h3 className="mt-3 font-display text-base font-semibold">
                Live program catalog unavailable
              </h3>
              <p className={`mx-auto mt-1.5 max-w-md text-sm ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                {error}
              </p>
              <div className="mt-5 flex flex-wrap justify-center gap-3">
                <button
                  type="button"
                  onClick={() => setReloadKey((k) => k + 1)}
                  className="inline-flex min-h-[44px] items-center gap-2 rounded-full bg-[#F39924] px-5 py-2 text-xs font-semibold text-[#071A2B] hover:bg-[#fbb454]"
                >
                  <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
                  Retry
                </button>
                {isInteractiveVariant && onOpenModal ? (
                  <button
                    type="button"
                    onClick={(e) => onOpenModal(null, e.currentTarget)}
                    className={`inline-flex min-h-[44px] items-center gap-2 rounded-full border px-5 py-2 text-xs font-semibold ${
                      isDark
                        ? "border-white/20 text-white hover:bg-white/10"
                        : "border-[#E2E8F0] text-[#133B5D] hover:bg-slate-50"
                    }`}
                  >
                    {isCoursesVariant ? "Talk to an Advisor" : "Apply for New Batch"}
                  </button>
                ) : (
                  <Link
                    to="/programs"
                    className={`inline-flex min-h-[44px] items-center gap-2 rounded-full border px-5 py-2 text-xs font-semibold ${
                      isDark
                        ? "border-white/20 text-white hover:bg-white/10"
                        : "border-[#E2E8F0] text-[#133B5D] hover:bg-slate-50"
                    }`}
                  >
                    Browse program overview
                  </Link>
                )}
              </div>

              {/* Clearly labeled offline track links / selectors (no fabricated live course cards) */}
              <div
                className={`mt-7 border-t pt-6 text-left ${
                  isDark ? "border-white/10" : "border-[#E2E8F0]"
                }`}
              >
                <p
                  className={`text-center font-mono text-[11px] font-medium uppercase tracking-[0.16em] ${
                    isDark ? "text-slate-400" : "text-[#475569]"
                  }`}
                >
                  Offline Overview &middot; Core KINI Learning Tracks
                </p>
                <div className="mt-4 grid grid-cols-1 gap-2.5 sm:grid-cols-2 lg:grid-cols-4">
                  {[
                    "Web Development",
                    "AI & Machine Learning",
                    "DevOps & Cloud",
                    "Data Analytics & Power BI",
                  ].map((trackName) =>
                    isInteractiveVariant ? (
                      <button
                        key={trackName}
                        type="button"
                        onClick={() =>
                          setSelectedOfflineTrack((prev) =>
                            prev === trackName ? null : trackName,
                          )
                        }
                        aria-pressed={selectedOfflineTrack === trackName}
                        className={`flex min-h-[44px] items-center justify-between rounded-xl border px-4 py-2.5 text-left text-xs font-semibold transition-colors ${
                          selectedOfflineTrack === trackName
                            ? "border-[#F39924] bg-[#F39924]/15 text-[#F39924]"
                            : isDark
                              ? "border-white/10 bg-[#071A2B]/60 text-slate-200 hover:border-[#F39924]/50"
                              : "border-[#E2E8F0] bg-[#FAF9F6] text-[#133B5D] hover:border-[#133B5D]/40"
                        }`}
                      >
                        <span>{trackName}</span>
                        <ArrowRight className="h-3.5 w-3.5 shrink-0 text-[#F39924]" aria-hidden="true" />
                      </button>
                    ) : (
                      <Link
                        key={trackName}
                        to="/programs"
                        className={`flex min-h-[44px] items-center justify-between rounded-xl border px-4 py-2.5 text-xs font-semibold transition-colors ${
                          isDark
                            ? "border-white/10 bg-[#071A2B]/60 text-slate-200 hover:border-[#F39924]/50"
                            : "border-[#E2E8F0] bg-[#FAF9F6] text-[#133B5D] hover:border-[#133B5D]/40"
                        }`}
                      >
                        <span>{trackName}</span>
                        <ArrowRight className="h-3.5 w-3.5 shrink-0 text-[#F39924]" aria-hidden="true" />
                      </Link>
                    ),
                  )}
                </div>

                {isInteractiveVariant && selectedOfflineTrack && (
                  <div
                    className={`mt-4 flex flex-col items-start justify-between gap-3 rounded-xl border p-4 sm:flex-row sm:items-center ${
                      isDark
                        ? "border-white/10 bg-[#071A2B]/70 text-slate-200"
                        : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
                    }`}
                  >
                    <p className="text-xs leading-relaxed">
                      <span className="font-semibold">{selectedOfflineTrack}</span> is an offline
                      track overview. Live open cohorts appear automatically when the catalog API is
                      available.
                    </p>
                    {onOpenModal && (
                      <button
                        type="button"
                        onClick={(e) => onOpenModal({ title: selectedOfflineTrack }, e.currentTarget)}
                        className="inline-flex min-h-[44px] shrink-0 items-center gap-1.5 rounded-full bg-[#F39924] px-4 py-2 text-xs font-semibold text-[#071A2B] hover:bg-[#fbb454]"
                      >
                        <span>Enquire for Track</span>
                        <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
                      </button>
                    )}
                  </div>
                )}
              </div>
            </div>
          ) : filteredCourses.length === 0 ? (
            <div
              className={`rounded-2xl border p-8 text-center ${
                isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"
              }`}
            >
              <p className="text-sm font-semibold">No programs match your current filter.</p>
              <button
                type="button"
                onClick={clearFilters}
                className={`mt-3 text-sm font-semibold underline underline-offset-4 ${
                  isDark ? "text-[#F39924]" : "text-[#B6630F]"
                }`}
              >
                Clear filters and show all
              </button>
            </div>
          ) : (
            <AnimatePresence mode="wait">
              <motion.div
                key={`${search}-${selectedCategory}-${visibleCount}`}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.3, ease: [0.22, 1, 0.36, 1] }}
                className={
                  isCoursesVariant
                    ? "grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4"
                    : "grid grid-cols-1 gap-6 md:grid-cols-2 lg:grid-cols-3"
                }
              >
                {displayedCourses.map((course) => (
                  <CourseCard key={course.id} course={course} isDark={isDark} />
                ))}
              </motion.div>
            </AnimatePresence>
          )}
        </div>

        {isCoursesVariant && !loading && !error && filteredCourses.length > visibleCount && (
          <div className="mt-10 flex justify-center">
            <button
              type="button"
              onClick={() => setVisibleCount((prev) => prev + 8)}
              className="inline-flex min-h-[44px] items-center gap-2 rounded-full bg-[#133B5D] px-7 py-2.5 text-sm font-semibold text-white transition-colors hover:bg-[#1f4a70] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
            >
              <span>
                Show More Courses ({filteredCourses.length - visibleCount} more)
              </span>
              <ArrowRight className="h-4 w-4" aria-hidden="true" />
            </button>
          </div>
        )}

        {limit && !loading && !error && filteredCourses.length > 0 && (
          <div className="mt-10 flex justify-center">
            <Link
              to="/programs"
              className="inline-flex min-h-[44px] items-center gap-2 rounded-full bg-[#133B5D] px-7 py-2.5 text-sm font-semibold text-white transition-colors hover:bg-[#1f4a70]"
            >
              <span>View All Courses</span>
              <ArrowRight className="h-4 w-4" aria-hidden="true" />
            </Link>
          </div>
        )}
      </div>
    </section>
  );
}
