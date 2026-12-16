# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

- **Learners & Career Switchers:** Students and working professionals seeking structured live technical training, production-grade projects, internships, and placement support.
- **Organizations & HR Teams:** Enterprises seeking corporate upskilling and talent pipelines.
- **Authenticated Portal Users:** Students, Mentors, Organizations, and HR admins accessing `/login` and `/dashboard` (outside landing redesign scope).

## Product Purpose

KINI (Kini EduHub / Kini Edx Hub, `pirnavedutech`) is a corporate training, live cohort, internship, and placement-assistance platform based in Madhapur, Hyderabad, Telangana. The public landing experience converts prospective learners and enterprise teams into program enquiries, enrollments, and platform sign-ins.

## Positioning

Combines mentor-led live technical cohorts, real-world project internships, an interactive Career Roadmap Generator, and live public catalog enrollment (`/enrollment`) under one unified training-to-placement platform.

## Operating Context

- **Public Marketing & Discovery Routes:** `/`, `/about`, `/programs`, `/contact`, `/login`, `/register`, `/enrollment`.
- **Interactive Tools:** Career Roadmap Generator, Live Public Course Catalog (`/api` via `getPublicCourses`) with `/enrollment` handoff, Kini AI Assistant, Advisor Enquiry (`GetInTouchModal` / `EnquiryWidget`), Registration (`RegisterModal`), Newsletter subscription, and WhatsApp support (`+91 90001 98239`).
- **Live Programs:** Python Programming, Web Development (React, Node.js & Laravel), Full Stack Java, Cybersecurity, Data Analytics & Power BI, AI & GenAI, .NET Engineering, Cloud & DevOps, Data Science, Leadership.

## Capabilities and Constraints

- Distinguish live API-fetched courses from fallback catalog listings.
- Preserve existing datasets (`homeData.js`, `Testimonials.jsx`, `FAQ.jsx`) in source; publish only verified/factual content.
- Never invent unverified salary averages, refund promises, cohort caps, or placement guarantees.
- Public landing styling and tokens remain strictly scoped under `body.kini-landing` so authenticated portals remain unaffected.

## Evidence on Hand

- Approved local Hero photography in `frontend/public/assets/hero/` (`hero-fullstack.jpg`, `hero-ai.jpg`, `hero-devops.jpg`, `hero-data.jpg`), plus portal screenshots and illustrations in `frontend/public/assets/`.
- Verified business copy, program tracks, and contact channels in `frontend/src/landing/`.
- Live public course catalog API (`getPublicCourses`) may be unavailable offline or cross-origin in local preview, requiring calm fallback states.

## Product Principles

- **Credibility Over Hype:** Show real programs, concrete tracks, and verified business details without fabricated claims.
- **Clarity First:** Keep discovery, enquiry, and enrollment flows scannable and accessible across desktop and mobile.
- **Portal Isolation:** Keep landing page tokens and layout changes strictly isolated from authenticated student, mentor, HR, and organization portals.
