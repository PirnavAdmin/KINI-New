import apiClient from "./apiClient";
import { coursePosterUrl } from "@/pages/courses/coursePosterUtils";

const DESCRIPTION_FALLBACK =
  "Live, mentor-led sessions with hands-on projects. Enroll to get the full curriculum.";

const GRADIENTS = [
  "from-[#133B5D] to-[#1F4A70]",
  "from-[#0F2E49] to-[#35608A]",
  "from-[#133B5D] to-[#B6630F]",
];

const inr = new Intl.NumberFormat("en-IN", {
  style: "currency",
  currency: "INR",
  maximumFractionDigits: 0,
});

export function formatCoursePrice(price) {
  const amount = Number(price);
  return Number.isFinite(amount) && amount > 0 ? inr.format(amount) : "Contact for fee";
}

export function mapPublicCourse(course, index = 0) {
  if (!course || typeof course !== "object") return null;
  const title = String(course.courseName ?? course.title ?? "").trim() || "Untitled program";
  const totalAssessments = Number(course.totalAssessments) || 0;
  const priceLabel = formatCoursePrice(course.price);
  const id = course.courseId ?? course.id;
  const batchNames = Array.isArray(course.batchNames) ? course.batchNames.filter(Boolean) : [];
  const pdfUrl = typeof course.pdfUrl === "string" && course.pdfUrl.trim() ? course.pdfUrl.trim() : null;

  return {
    id,
    title,
    letter: title.charAt(0).toUpperCase(),
    category: course.category?.trim() || "",
    poster: coursePosterUrl(course.posterUrl),
    desc: course.description?.trim() || DESCRIPTION_FALLBACK,
    hasCustomDescription: Boolean(course.description?.trim()),
    duration: course.duration || "Duration to be announced",
    level: course.level || "",
    price: priceLabel,
    organizationName: course.organizationName || "",
    totalAssessments,
    batchNames,
    pdfUrl,
    gradient: GRADIENTS[index % GRADIENTS.length],
    enrollment: {
      id,
      courseId: id,
      title,
      price: Number(course.price),
      duration: course.duration || "",
      level: course.level || "",
      organizationId: course.organizationId,
      organizationName: course.organizationName || "",
    },
    details: [
      course.level && `${course.level} level`,
      course.duration && `${course.duration} program`,
      `Course fee: ${priceLabel}`,
      totalAssessments > 0 && `${totalAssessments} assessment${totalAssessments === 1 ? "" : "s"}`,
      course.organizationName && `Offered by ${course.organizationName}`,
    ].filter(Boolean),
  };
}

const SESSION_PREFIX = "kini_public_program_";

export function writeCachedPublicProgram(course) {
  if (!course?.id || typeof window === "undefined") return;
  try {
    window.sessionStorage.setItem(`${SESSION_PREFIX}${course.id}`, JSON.stringify(course));
  } catch {
    // Ignore storage quota or private-mode restrictions
  }
}

export function readCachedPublicProgram(courseId) {
  if (!courseId || typeof window === "undefined") return null;
  try {
    const raw = window.sessionStorage.getItem(`${SESSION_PREFIX}${courseId}`);
    if (!raw) return null;
    const parsed = JSON.parse(raw);
    return parsed && String(parsed.id) === String(courseId) ? parsed : null;
  } catch {
    return null;
  }
}

// GET /api/v1/courses/public is anonymous: published courses of the institute
// this site belongs to (the server decides which: PublicSite:OrganizationId),
// never other institutes'. This client never attaches a bearer token, so the
// catalogue looks the same whether or not someone is signed in.
// Answers { data: [...], totalRecords, pageNumber, pageSize, totalPages }.
export async function getPublicCourses({ search, page = 1, pageSize = 10, signal } = {}) {
  const { data } = await apiClient.get("/api/v1/courses/public", {
    params: {
      search: search?.trim() || undefined,
      sortBy: "courseName",
      sortOrder: "asc",
      page,
      pageSize,
    },
    // ngrok's free tunnel answers browser requests with an HTML warning
    // page unless this header is present. Requests stay same-origin (Vite
    // proxy in dev, nginx in production), so it adds no CORS preflight.
    headers: { "ngrok-skip-browser-warning": "true" },
    signal,
  });
  // An HTML page or other non-catalogue body is a failure, not "no courses".
  if (!data || typeof data !== "object" || !Array.isArray(data.data)) {
    throw new Error("The course catalogue returned an unexpected response.");
  }
  return {
    courses: data.data,
    totalRecords: Number(data?.totalRecords) || 0,
    totalPages: Number(data?.totalPages) || 0,
  };
}

export function courseCatalogErrorMessage(error) {
  const response = error?.response;
  if (!response) {
    if (error?.code === "ECONNABORTED") return "The course catalogue took too long to respond.";
    return "We couldn't reach the course catalogue. Check your connection and try again.";
  }
  // ngrok answers for an offline tunnel itself (ERR_NGROK_3200 → 404),
  // so the backend never saw the request.
  if (response.headers?.["ngrok-error-code"]) return "The course server is offline right now. Please try again shortly.";
  if (response.status === 404) return "The course catalogue wasn't found on the server (404).";
  if (response.status >= 500) return "The course catalogue hit a server error. Please try again shortly.";
  return "We couldn't load programs right now. Please try again.";
}
