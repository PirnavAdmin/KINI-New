import { Suspense, lazy, useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Link, useLocation, useNavigate, useParams } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  BookOpen,
  Building2,
  Calendar,
  CheckCircle2,
  ChevronRight,
  ClipboardCheck,
  Clock,
  FileText,
  Layers,
  MessageSquare,
  RotateCcw,
  ShieldCheck,
  Tag,
} from "lucide-react";
import Navbar from "@landing-shared/components/navbar";
import Seo from "@landing-shared/components/Seo";
import { useThemeContext } from "@landing-shared/context/ThemeContext";
import { ROUTES } from "@shared/constants/routeConstants";
import { writeEnrollmentDraft } from "@features/enrollment/utils/enrollmentDraft";
import {
  courseCatalogErrorMessage,
  getPublicCourses,
  mapPublicCourse,
  readCachedPublicProgram,
  writeCachedPublicProgram,
} from "@landing-shared/services/courseCatalogService";

const Footer = lazy(() => import("@landing-shared/components/Footer"));
const EnquiryWidget = lazy(() => import("./EnquiryWidget"));

const EASE = [0.22, 1, 0.36, 1];

const WORKSPACE_TABS = [
  { id: "overview", label: "Overview", icon: BookOpen },
  { id: "delivery", label: "Assessment & Delivery", icon: ClipboardCheck },
  { id: "admissions", label: "Admissions & Support", icon: ShieldCheck },
];

function resolveHeroBackdrop(course) {
  const haystack = `${course?.title || ""} ${course?.category || ""}`.toLowerCase();
  if (/(ai|ml|machine learning|genai|data science)/.test(haystack)) {
    return "/assets/hero/hero-ai.jpg";
  }
  if (/(devops|cloud|cyber|security|docker|kubernetes|aws)/.test(haystack)) {
    return "/assets/hero/hero-devops.jpg";
  }
  if (/(data|analytics|power bi|testing|rpa|automation|sql)/.test(haystack)) {
    return "/assets/hero/hero-data.jpg";
  }
  return "/assets/hero/hero-fullstack.jpg";
}

function ProgramPosterFrame({ course }) {
  const [failedSrc, setFailedSrc] = useState(null);
  const showPoster = Boolean(course?.poster) && failedSrc !== course.poster;

  return (
    <div className="relative overflow-hidden rounded-2xl border border-white/15 bg-[#0F2E49]/90 shadow-[0_24px_60px_-20px_rgba(0,0,0,0.65)]">
      <div className="relative aspect-[16/10] w-full overflow-hidden bg-[#071A2B]">
        {showPoster ? (
          <img
            src={course.poster}
            alt={`${course.title} course poster`}
            width={640}
            height={400}
            loading="eager"
            onError={() => setFailedSrc(course.poster)}
            className="h-full w-full object-cover"
          />
        ) : (
          <div className="flex h-full w-full flex-col items-center justify-center gap-3 bg-gradient-to-br from-[#133B5D] to-[#071A2B] p-6 text-center">
            <div className="flex h-16 w-16 items-center justify-center rounded-2xl border border-[#F39924]/40 bg-[#F39924]/15 font-display text-3xl font-bold text-[#F39924]">
              {course?.letter || "K"}
            </div>
            <p className="font-mono text-[11px] uppercase tracking-[0.18em] text-slate-300">
              {course?.level || "Live Program"}
            </p>
          </div>
        )}
      </div>

      <div className="flex items-center justify-between gap-3 border-t border-white/10 bg-[#071A2B]/90 px-4 py-3 text-xs text-slate-200">
        <span className="truncate font-medium">
          {course?.organizationName ? `Offered by ${course.organizationName}` : "Kini Edx Hub"}
        </span>
        <span className="shrink-0 font-mono font-semibold text-[#F39924]">{course?.price}</span>
      </div>
    </div>
  );
}

function ProgramDetailsSkeleton({ isDark }) {
  const bar = isDark ? "bg-white/10" : "bg-slate-200";
  return (
    <div className="animate-pulse">
      <div className="bg-[#071A2B] py-12 sm:py-16">
        <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
          <div className="h-4 w-48 rounded bg-white/10" />
          <div className="mt-5 h-10 w-2/3 max-w-xl rounded bg-white/10" />
          <div className="mt-4 h-5 w-1/2 max-w-lg rounded bg-white/10" />
          <div className="mt-7 flex gap-3">
            <div className="h-12 w-36 rounded-full bg-white/15" />
            <div className="h-12 w-40 rounded-full bg-white/10" />
          </div>
        </div>
      </div>
      <div className="mx-auto max-w-[1400px] px-4 py-12 sm:px-6 lg:px-8">
        <div className="grid gap-8 lg:grid-cols-12">
          <div className={`h-80 rounded-2xl lg:col-span-7 ${bar}`} />
          <div className={`h-72 rounded-2xl lg:col-span-5 ${bar}`} />
        </div>
      </div>
    </div>
  );
}

export default function ProgramDetails() {
  const { courseId } = useParams();
  const location = useLocation();
  const navigate = useNavigate();
  const { isDark } = useThemeContext();
  const shouldReduceMotion = useReducedMotion();

  const immediateCourse = useMemo(() => {
    const stateCourse = location.state?.course;
    if (stateCourse && String(stateCourse.id) === String(courseId)) {
      return stateCourse;
    }
    return readCachedPublicProgram(courseId);
  }, [courseId, location.state]);

  const [fetchedCourse, setFetchedCourse] = useState(null);
  const [loading, setLoading] = useState(() => !immediateCourse);
  const [error, setError] = useState("");
  const [notFound, setNotFound] = useState(false);
  const [reloadKey, setReloadKey] = useState(0);
  const [activeTab, setActiveTab] = useState("overview");
  const [isEnquiryOpen, setIsEnquiryOpen] = useState(false);

  const course = immediateCourse || fetchedCourse;
  const tabRefs = useRef([]);

  useEffect(() => {
    if (immediateCourse) {
      writeCachedPublicProgram(immediateCourse);
      return undefined;
    }

    const controller = new AbortController();
    let ignore = false;

    const loadSingleProgram = async () => {
      setLoading(true);
      setError("");
      setNotFound(false);
      try {
        // Single-request lookup against the supported catalog endpoint (first 100 items)
        const { courses } = await getPublicCourses({
          page: 1,
          pageSize: 100,
          signal: controller.signal,
        });
        if (ignore) return;
        const matchIndex = courses.findIndex(
          (item) => String(item.courseId) === String(courseId)
        );
        if (matchIndex >= 0) {
          const mapped = mapPublicCourse(courses[matchIndex], matchIndex);
          setFetchedCourse(mapped);
          writeCachedPublicProgram(mapped);
        } else {
          setFetchedCourse(null);
          setNotFound(true);
        }
      } catch (err) {
        if (ignore || err?.code === "ERR_CANCELED") return;
        setError(courseCatalogErrorMessage(err));
      } finally {
        if (!ignore) setLoading(false);
      }
    };

    loadSingleProgram();
    return () => {
      ignore = true;
      controller.abort();
    };
  }, [courseId, immediateCourse, reloadKey]);

  const handleEnroll = useCallback(() => {
    if (!course) return;
    writeEnrollmentDraft({
      course: course.enrollment,
      organizationId: course.enrollment?.organizationId,
      step: "landing",
    });
    navigate(`${ROUTES.PUBLIC.ENROLLMENT}?courseId=${encodeURIComponent(course.id)}`);
  }, [course, navigate]);

  const handleTabKeyDown = useCallback((event, index) => {
    const total = WORKSPACE_TABS.length;
    let nextIndex = null;

    if (event.key === "ArrowRight") nextIndex = (index + 1) % total;
    else if (event.key === "ArrowLeft") nextIndex = (index - 1 + total) % total;
    else if (event.key === "Home") nextIndex = 0;
    else if (event.key === "End") nextIndex = total - 1;

    if (nextIndex !== null) {
      event.preventDefault();
      setActiveTab(WORKSPACE_TABS[nextIndex].id);
      tabRefs.current[nextIndex]?.focus();
    }
  }, []);

  const heroBackdrop = resolveHeroBackdrop(course);

  return (
    <div
      className={`min-h-screen transition-colors duration-300 ${
        isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <Seo
        title={course?.title || "Program Details"}
        description={
          course?.desc ||
          "Explore live cohort details, duration, fee, and enrollment options at Kini Edx Hub."
        }
        path={`/programs/${courseId || ""}`}
      />
      <Navbar />

      <main id="main-content" className="pb-20 lg:pb-0">
        {loading ? (
          <ProgramDetailsSkeleton isDark={isDark} />
        ) : error ? (
          <section className="mx-auto max-w-3xl px-4 py-16 sm:px-6 lg:py-24">
            <div
              className={`rounded-2xl border p-8 text-center shadow-sm ${
                isDark
                  ? "border-white/12 bg-[#0F2E49] text-white"
                  : "border-[#E2E8F0] bg-white text-[#0F172A]"
              }`}
            >
              <AlertCircle className="mx-auto h-10 w-10 text-[#F39924]" aria-hidden="true" />
              <h1 className="mt-4 font-display text-2xl font-bold">
                Unable to load program details
              </h1>
              <p
                className={`mt-2 text-sm leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                {error}
              </p>
              <div className="mt-6 flex flex-wrap justify-center gap-3">
                <button
                  type="button"
                  onClick={() => setReloadKey((k) => k + 1)}
                  className="inline-flex min-h-[44px] cursor-pointer items-center gap-2 rounded-full bg-[#F39924] px-6 py-2.5 text-xs font-semibold text-[#071A2B] hover:bg-[#fbb454]"
                >
                  <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>Try Again</span>
                </button>
                <Link
                  to="/programs"
                  className={`inline-flex min-h-[44px] items-center gap-2 rounded-full border px-6 py-2.5 text-xs font-semibold transition-colors ${
                    isDark
                      ? "border-white/20 text-white hover:bg-white/10"
                      : "border-[#E2E8F0] text-[#0F172A] hover:border-[#133B5D]/40"
                  }`}
                >
                  <ArrowLeft className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>Browse All Programs</span>
                </Link>
              </div>
            </div>
          </section>
        ) : notFound || !course ? (
          <section className="mx-auto max-w-3xl px-4 py-16 sm:px-6 lg:py-24">
            <div
              className={`rounded-2xl border p-8 text-center shadow-sm ${
                isDark
                  ? "border-white/12 bg-[#0F2E49] text-white"
                  : "border-[#E2E8F0] bg-white text-[#0F172A]"
              }`}
            >
              <BookOpen className="mx-auto h-10 w-10 text-[#F39924]" aria-hidden="true" />
              <h1 className="mt-4 font-display text-2xl font-bold">
                Program details unavailable directly
              </h1>
              <p
                className={`mt-2 text-sm leading-relaxed ${
                  isDark ? "text-slate-300" : "text-[#475569]"
                }`}
              >
                This program could not be resolved in the initial public catalog window, or may
                have been updated. Browse all live programs or speak with an advisor.
              </p>
              <div className="mt-6 flex flex-wrap justify-center gap-3">
                <Link
                  to="/programs"
                  className="inline-flex min-h-[44px] items-center gap-2 rounded-full bg-[#F39924] px-6 py-2.5 text-xs font-semibold text-[#071A2B] hover:bg-[#fbb454]"
                >
                  <ArrowLeft className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>Browse All Programs</span>
                </Link>
                <button
                  type="button"
                  onClick={() => setIsEnquiryOpen(true)}
                  className={`inline-flex min-h-[44px] cursor-pointer items-center gap-2 rounded-full border px-6 py-2.5 text-xs font-semibold transition-colors ${
                    isDark
                      ? "border-white/20 text-white hover:bg-white/10"
                      : "border-[#E2E8F0] text-[#0F172A] hover:border-[#133B5D]/40"
                  }`}
                >
                  <MessageSquare className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                  <span>Talk to an Advisor</span>
                </button>
              </div>
            </div>
          </section>
        ) : (
          <>
            {/* Cinematic Course Hero */}
            <section
              aria-labelledby="program-details-heading"
              className="relative overflow-hidden bg-[#071A2B] py-10 text-white sm:py-14 lg:py-16"
            >
              {/* Course-specific photographic backdrop with directional navy scrim */}
              <div aria-hidden="true" className="pointer-events-none absolute inset-0">
                <img
                  src={heroBackdrop}
                  alt=""
                  width={1920}
                  height={1080}
                  loading="eager"
                  className="h-full w-full object-cover object-center opacity-35"
                />
                <div
                  className="absolute inset-0"
                  style={{
                    background:
                      "linear-gradient(96deg, rgba(7, 26, 43, 0.97) 0%, rgba(7, 26, 43, 0.88) 48%, rgba(7, 26, 43, 0.72) 100%)",
                  }}
                />
              </div>

              <div className="relative z-10 mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
                {/* Breadcrumb */}
                <nav aria-label="Breadcrumb" className="mb-5 flex flex-wrap items-center gap-2 text-xs text-slate-300">
                  <Link to="/" className="transition-colors hover:text-white">
                    Home
                  </Link>
                  <ChevronRight className="h-3.5 w-3.5 text-slate-500" aria-hidden="true" />
                  <Link to="/programs" className="transition-colors hover:text-white">
                    Programs
                  </Link>
                  <ChevronRight className="h-3.5 w-3.5 text-slate-500" aria-hidden="true" />
                  <span className="font-medium text-[#F39924]" aria-current="page">
                    {course.title}
                  </span>
                </nav>

                <div className="grid items-center gap-8 lg:grid-cols-12 lg:gap-12">
                  {/* Left: Course Headline, Metadata & CTAs */}
                  <div className="lg:col-span-7">
                    <p className="font-mono text-xs font-semibold uppercase tracking-[0.18em] text-[#F39924]">
                      {course.category || course.level || "Live Cohort Program"}
                    </p>

                    <div className="mt-3 overflow-hidden">
                      <motion.h1
                        id="program-details-heading"
                        initial={shouldReduceMotion ? false : { y: 28, opacity: 0 }}
                        animate={{ y: 0, opacity: 1 }}
                        transition={{ duration: shouldReduceMotion ? 0.01 : 0.8, ease: EASE }}
                        className="font-display text-[2rem] font-bold leading-[1.08] tracking-tight text-white sm:text-5xl"
                        style={{ textWrap: "balance" }}
                      >
                        {course.title}
                      </motion.h1>
                    </div>

                    <p className="mt-4 max-w-2xl text-sm leading-relaxed text-slate-200 sm:text-base">
                      {course.desc}
                    </p>

                    {/* Verified Metadata Pills */}
                    <div className="mt-5 flex flex-wrap gap-2.5 font-mono text-xs text-slate-200">
                      <span className="inline-flex items-center gap-1.5 rounded-lg border border-white/15 bg-white/[0.06] px-3 py-1.5">
                        <Clock className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                        {course.duration}
                      </span>
                      {course.level && (
                        <span className="inline-flex items-center gap-1.5 rounded-lg border border-white/15 bg-white/[0.06] px-3 py-1.5">
                          <Layers className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                          {course.level}
                        </span>
                      )}
                      <span className="inline-flex items-center gap-1.5 rounded-lg border border-white/15 bg-white/[0.06] px-3 py-1.5">
                        <Tag className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                        {course.price}
                      </span>
                      {course.organizationName && (
                        <span className="inline-flex items-center gap-1.5 rounded-lg border border-white/15 bg-white/[0.06] px-3 py-1.5">
                          <Building2 className="h-3.5 w-3.5 text-[#F39924]" aria-hidden="true" />
                          {course.organizationName}
                        </span>
                      )}
                    </div>

                    <div className="mt-7 flex flex-wrap items-center gap-3.5">
                      <button
                        type="button"
                        onClick={handleEnroll}
                        className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full bg-[#F39924] px-7 py-3 text-sm font-semibold text-[#071A2B] shadow-[0_12px_28px_-10px_rgba(243,153,36,0.5)] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                      >
                        <span>Enroll Now</span>
                        <ArrowRight className="h-4 w-4" aria-hidden="true" />
                      </button>

                      <button
                        type="button"
                        onClick={() => setIsEnquiryOpen(true)}
                        className="inline-flex min-h-[46px] cursor-pointer items-center justify-center gap-2 rounded-full border border-white/25 bg-white/[0.06] px-6 py-3 text-sm font-semibold text-white transition-colors hover:border-white/45 hover:bg-white/[0.12] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                      >
                        <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                        <span>Talk to an Advisor</span>
                      </button>
                    </div>
                  </div>

                  {/* Right: Course Poster / Monogram Preview */}
                  <div className="lg:col-span-5">
                    <ProgramPosterFrame course={course} />
                  </div>
                </div>
              </div>
            </section>

            {/* Interactive Two-Column Program Workspace */}
            <section className="mx-auto max-w-[1400px] px-4 py-10 sm:px-6 sm:py-14 lg:px-8">
              <div className="grid items-start gap-8 lg:grid-cols-12 lg:gap-10">
                {/* Left 7 Cols: Animated Segmented Tabs */}
                <div className="lg:col-span-7">
                  <div
                    role="tablist"
                    aria-label="Program information sections"
                    className={`mb-6 grid grid-cols-1 gap-1.5 rounded-xl border p-1 sm:grid-cols-3 ${
                      isDark
                        ? "border-white/12 bg-[#0B2237]"
                        : "border-[#E2E8F0] bg-white"
                    }`}
                  >
                    {WORKSPACE_TABS.map((tab, idx) => {
                      const Icon = tab.icon;
                      const isSelected = activeTab === tab.id;
                      return (
                        <button
                          key={tab.id}
                          ref={(el) => {
                            tabRefs.current[idx] = el;
                          }}
                          id={`program-tab-${tab.id}`}
                          type="button"
                          role="tab"
                          aria-selected={isSelected}
                          aria-controls={`program-panel-${tab.id}`}
                          tabIndex={isSelected ? 0 : -1}
                          onClick={() => setActiveTab(tab.id)}
                          onKeyDown={(e) => handleTabKeyDown(e, idx)}
                          className={`relative flex min-h-[44px] cursor-pointer items-center justify-center gap-2 rounded-lg px-3 py-2 text-xs font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                            isSelected
                              ? "text-[#071A2B]"
                              : isDark
                                ? "text-slate-300 hover:text-white"
                                : "text-[#475569] hover:text-[#0F172A]"
                          }`}
                        >
                          {isSelected && (
                            <motion.span
                              layoutId="program-details-tab-pill"
                              transition={
                                shouldReduceMotion
                                  ? { duration: 0.01 }
                                  : { duration: 0.25, ease: EASE }
                              }
                              aria-hidden="true"
                              className="absolute inset-0 rounded-lg bg-[#F39924]"
                            />
                          )}
                          <Icon className="relative z-10 h-4 w-4 shrink-0" aria-hidden="true" />
                          <span className="relative z-10">{tab.label}</span>
                        </button>
                      );
                    })}
                  </div>

                  <div
                    className={`rounded-2xl border p-5 sm:p-7 ${
                      isDark
                        ? "border-white/12 bg-[#0F2E49]"
                        : "border-[#E2E8F0] bg-white shadow-sm"
                    }`}
                  >
                    <AnimatePresence mode="wait" initial={false}>
                      {activeTab === "overview" && (
                        <motion.div
                          key="overview"
                          id="program-panel-overview"
                          role="tabpanel"
                          aria-labelledby="program-tab-overview"
                          initial={shouldReduceMotion ? false : { opacity: 0, x: 14 }}
                          animate={{ opacity: 1, x: 0 }}
                          exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, x: -14 }}
                          transition={{ duration: shouldReduceMotion ? 0.01 : 0.24, ease: EASE }}
                          className="space-y-6"
                        >
                          <div>
                            <h2 className="font-display text-xl font-bold">
                              Program Overview
                            </h2>
                            <p
                              className={`mt-2 text-sm leading-relaxed ${
                                isDark ? "text-slate-300" : "text-[#475569]"
                              }`}
                            >
                              {course.desc}
                            </p>
                          </div>

                          {course.details?.length > 0 && (
                            <div
                              className={`border-t pt-5 ${
                                isDark ? "border-white/10" : "border-[#E2E8F0]"
                              }`}
                            >
                              <h3 className="font-display text-sm font-semibold">
                                Verified Program Details
                              </h3>
                              <ul className="mt-3 grid gap-2.5 sm:grid-cols-2">
                                {course.details.map((detail) => (
                                  <li
                                    key={detail}
                                    className={`flex items-start gap-2.5 rounded-xl border p-3 text-xs font-medium ${
                                      isDark
                                        ? "border-white/10 bg-[#071A2B]/60 text-slate-200"
                                        : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
                                    }`}
                                  >
                                    <CheckCircle2
                                      className="mt-0.5 h-4 w-4 shrink-0 text-[#F39924]"
                                      aria-hidden="true"
                                    />
                                    <span>{detail}</span>
                                  </li>
                                ))}
                              </ul>
                            </div>
                          )}
                        </motion.div>
                      )}

                      {activeTab === "delivery" && (
                        <motion.div
                          key="delivery"
                          id="program-panel-delivery"
                          role="tabpanel"
                          aria-labelledby="program-tab-delivery"
                          initial={shouldReduceMotion ? false : { opacity: 0, x: 14 }}
                          animate={{ opacity: 1, x: 0 }}
                          exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, x: -14 }}
                          transition={{ duration: shouldReduceMotion ? 0.01 : 0.24, ease: EASE }}
                          className="space-y-5"
                        >
                          <div>
                            <h2 className="font-display text-xl font-bold">
                              Assessment &amp; Delivery
                            </h2>
                            <p
                              className={`mt-2 text-sm leading-relaxed ${
                                isDark ? "text-slate-300" : "text-[#475569]"
                              }`}
                            >
                              Structured live cohort training with mentor guidance and practical
                              assessments.
                            </p>
                          </div>

                          <div className="grid gap-3 sm:grid-cols-2">
                            <div
                              className={`rounded-xl border p-4 ${
                                isDark
                                  ? "border-white/10 bg-[#071A2B]/60"
                                  : "border-[#E2E8F0] bg-[#FAF9F6]"
                              }`}
                            >
                              <p className="font-mono text-[11px] uppercase tracking-wider text-[#F39924]">
                                Assessments
                              </p>
                              <p className="mt-1 font-display text-lg font-bold">
                                {course.totalAssessments > 0
                                  ? `${course.totalAssessments} Published Assessment${
                                      course.totalAssessments === 1 ? "" : "s"
                                    }`
                                  : "Included in cohort"}
                              </p>
                            </div>

                            <div
                              className={`rounded-xl border p-4 ${
                                isDark
                                  ? "border-white/10 bg-[#071A2B]/60"
                                  : "border-[#E2E8F0] bg-[#FAF9F6]"
                              }`}
                            >
                              <p className="font-mono text-[11px] uppercase tracking-wider text-[#F39924]">
                                Active Batches
                              </p>
                              <p className="mt-1 font-display text-lg font-bold">
                                {course.batchNames?.length > 0
                                  ? course.batchNames.join(", ")
                                  : "Upcoming cohort"}
                              </p>
                            </div>
                          </div>

                          {course.pdfUrl && (
                            <div
                              className={`flex flex-wrap items-center justify-between gap-3 rounded-xl border p-4 ${
                                isDark
                                  ? "border-white/10 bg-[#071A2B]/60"
                                  : "border-[#E2E8F0] bg-[#FAF9F6]"
                              }`}
                            >
                              <div className="flex items-center gap-3">
                                <FileText className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
                                <div>
                                  <p className="text-sm font-semibold">Course Syllabus PDF</p>
                                  <p
                                    className={`text-xs ${
                                      isDark ? "text-slate-400" : "text-[#475569]"
                                    }`}
                                  >
                                    Published syllabus document for {course.title}
                                  </p>
                                </div>
                              </div>
                              <a
                                href={course.pdfUrl}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="inline-flex min-h-[40px] items-center gap-1.5 rounded-full bg-[#F39924] px-4 py-2 text-xs font-semibold text-[#071A2B] hover:bg-[#fbb454]"
                              >
                                <span>View PDF</span>
                                <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
                              </a>
                            </div>
                          )}
                        </motion.div>
                      )}

                      {activeTab === "admissions" && (
                        <motion.div
                          key="admissions"
                          id="program-panel-admissions"
                          role="tabpanel"
                          aria-labelledby="program-tab-admissions"
                          initial={shouldReduceMotion ? false : { opacity: 0, x: 14 }}
                          animate={{ opacity: 1, x: 0 }}
                          exit={shouldReduceMotion ? { opacity: 0 } : { opacity: 0, x: -14 }}
                          transition={{ duration: shouldReduceMotion ? 0.01 : 0.24, ease: EASE }}
                          className="space-y-5"
                        >
                          <div>
                            <h2 className="font-display text-xl font-bold">
                              Admissions &amp; Support
                            </h2>
                            <p
                              className={`mt-2 text-sm leading-relaxed ${
                                isDark ? "text-slate-300" : "text-[#475569]"
                              }`}
                            >
                              Proceed directly to enrollment or request guidance from a KINI
                              program advisor before enrolling.
                            </p>
                          </div>

                          <div className="space-y-3">
                            {[
                              {
                                step: "Step 1",
                                title: "Confirm Program & Details",
                                text: "Review your selected course fee, duration, and enter learner details on the enrollment page.",
                              },
                              {
                                step: "Step 2",
                                title: "Complete Payment Verification",
                                text: "Submit enrollment payment verification securely through the KINI checkout flow.",
                              },
                              {
                                step: "Step 3",
                                title: "Join Your Cohort",
                                text: "Receive batch onboarding details and portal access once enrollment is confirmed.",
                              },
                            ].map((item) => (
                              <div
                                key={item.step}
                                className={`flex items-start gap-3 rounded-xl border p-4 ${
                                  isDark
                                    ? "border-white/10 bg-[#071A2B]/60"
                                    : "border-[#E2E8F0] bg-[#FAF9F6]"
                                }`}
                              >
                                <span className="shrink-0 rounded-md bg-[#F39924]/15 px-2.5 py-1 font-mono text-[11px] font-semibold text-[#F39924]">
                                  {item.step}
                                </span>
                                <div>
                                  <h3 className="text-sm font-semibold">{item.title}</h3>
                                  <p
                                    className={`mt-1 text-xs leading-relaxed ${
                                      isDark ? "text-slate-300" : "text-[#475569]"
                                    }`}
                                  >
                                    {item.text}
                                  </p>
                                </div>
                              </div>
                            ))}
                          </div>
                        </motion.div>
                      )}
                    </AnimatePresence>
                  </div>
                </div>

                {/* Right 5 Cols: Sticky Enrollment Summary Card */}
                <aside className="lg:col-span-5 lg:sticky lg:top-24">
                  <div
                    className={`rounded-2xl border p-6 shadow-sm ${
                      isDark
                        ? "border-white/12 bg-[#0F2E49]"
                        : "border-[#E2E8F0] bg-white"
                    }`}
                  >
                    <p
                      className={`font-mono text-[11px] font-semibold uppercase tracking-[0.16em] ${
                        isDark ? "text-[#F39924]" : "text-[#B6630F]"
                      }`}
                    >
                      Enrollment Summary
                    </p>
                    <p className="mt-2 font-display text-3xl font-bold">{course.price}</p>

                    <dl
                      className={`mt-5 divide-y border-y text-sm ${
                        isDark
                          ? "divide-white/10 border-white/10"
                          : "divide-[#E2E8F0] border-[#E2E8F0]"
                      }`}
                    >
                      <div className="flex items-center justify-between py-3">
                        <dt className={`flex items-center gap-2 ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                          <Calendar className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                          <span>Duration</span>
                        </dt>
                        <dd className="font-semibold">{course.duration}</dd>
                      </div>

                      {course.level && (
                        <div className="flex items-center justify-between py-3">
                          <dt className={`flex items-center gap-2 ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                            <Layers className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                            <span>Level</span>
                          </dt>
                          <dd className="font-semibold">{course.level}</dd>
                        </div>
                      )}

                      {course.organizationName && (
                        <div className="flex items-center justify-between py-3">
                          <dt className={`flex items-center gap-2 ${isDark ? "text-slate-300" : "text-[#475569]"}`}>
                            <Building2 className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                            <span>Offered By</span>
                          </dt>
                          <dd className="font-semibold">{course.organizationName}</dd>
                        </div>
                      )}
                    </dl>

                    <div className="mt-6 space-y-3">
                      <button
                        type="button"
                        onClick={handleEnroll}
                        className="inline-flex min-h-[46px] w-full cursor-pointer items-center justify-center gap-2 rounded-full bg-[#F39924] px-6 py-3 text-sm font-semibold text-[#071A2B] transition-colors hover:bg-[#fbb454] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
                      >
                        <span>Enroll Now</span>
                        <ArrowRight className="h-4 w-4" aria-hidden="true" />
                      </button>

                      <button
                        type="button"
                        onClick={() => setIsEnquiryOpen(true)}
                        className={`inline-flex min-h-[46px] w-full cursor-pointer items-center justify-center gap-2 rounded-full border px-6 py-3 text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                          isDark
                            ? "border-white/20 bg-white/[0.04] text-white hover:bg-white/10"
                            : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A] hover:border-[#133B5D]/40"
                        }`}
                      >
                        <MessageSquare className="h-4 w-4 text-[#F39924]" aria-hidden="true" />
                        <span>Talk to an Advisor</span>
                      </button>
                    </div>
                  </div>
                </aside>
              </div>
            </section>

            {/* Mobile Sticky Enrollment Bar */}
            <div
              className={`fixed inset-x-0 bottom-0 z-30 border-t px-4 py-3 backdrop-blur-md lg:hidden ${
                isDark
                  ? "border-white/15 bg-[#071A2B]/95 text-white"
                  : "border-[#E2E8F0] bg-white/95 text-[#0F172A]"
              }`}
            >
              <div className="mx-auto flex max-w-xl items-center justify-between gap-3 pr-14">
                <div className="min-w-0">
                  <p className="truncate text-xs font-medium opacity-75">{course.title}</p>
                  <p className="font-display text-base font-bold">{course.price}</p>
                </div>
                <button
                  type="button"
                  onClick={handleEnroll}
                  className="inline-flex min-h-[44px] shrink-0 cursor-pointer items-center gap-1.5 rounded-full bg-[#F39924] px-5 py-2.5 text-xs font-semibold text-[#071A2B] hover:bg-[#fbb454]"
                >
                  <span>Enroll Now</span>
                  <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
                </button>
              </div>
            </div>
          </>
        )}
      </main>

      <Suspense fallback={null}>
        <Footer compact />
      </Suspense>

      {isEnquiryOpen && (
        <Suspense fallback={null}>
          <EnquiryWidget isOpen={isEnquiryOpen} onClose={() => setIsEnquiryOpen(false)} />
        </Suspense>
      )}
    </div>
  );
}
