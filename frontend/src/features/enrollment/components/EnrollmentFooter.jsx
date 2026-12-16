import { Link } from "react-router-dom";
import { ROUTES } from "@shared/constants/routeConstants";
import { BRAND } from "../theme";

// Real routes from src/landing/landingRoutes.jsx. Social links are left out
// until the project has configured profile URLs.
const LINKS = [
  { label: "Privacy Policy", to: "/privacy-policy" },
  { label: "Terms of Service", to: "/terms-conditions" },
  { label: "Contact Support", to: ROUTES.PUBLIC.CONTACT },
];

export default function EnrollmentFooter({ isDark }) {
  return (
    <footer
      className="mt-8 border-t transition-colors duration-300"
      style={{
        borderColor: isDark ? "rgba(255,255,255,0.1)" : "#E2E8F0",
        backgroundColor: isDark ? "#0B2237" : "#FFFFFF",
      }}
    >
      <div className="mx-auto flex max-w-[1400px] flex-col items-center justify-between gap-3 px-4 pt-5 pb-24 sm:px-6 md:flex-row md:py-5 md:pr-24 lg:px-8 lg:pr-28">
        <div className="flex min-w-0 flex-wrap items-center justify-center gap-x-4 gap-y-2 sm:flex-nowrap">
          <span
            className={`inline-flex items-center rounded-xl px-2.5 py-1 ${
              isDark ? "bg-white/95 shadow-sm ring-1 ring-white/15" : ""
            }`}
          >
            <img
              src="/assets/kini-logo-transparent-cropped.png"
              alt="KINI — Learn. Innovate. Lead."
              className="h-9 w-auto shrink-0 object-contain"
            />
          </span>
          <span className="text-center text-xs sm:text-left" style={{ color: isDark ? "#CBD5E1" : "#475569" }}>
            © {new Date().getFullYear()} KINI Edutech. All rights reserved.
          </span>
        </div>
        <nav aria-label="Footer" className="flex flex-wrap items-center justify-center gap-x-2 gap-y-1 pr-14 text-xs md:pr-0">
          {LINKS.map((link) => (
            <Link
              key={link.label}
              to={link.to}
              className="inline-flex min-h-[44px] items-center rounded-lg px-3 font-medium transition-colors hover:underline underline-offset-4 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
              style={{ color: isDark ? "#F8FAFC" : BRAND.primary }}
            >
              {link.label}
            </Link>
          ))}
        </nav>
      </div>
    </footer>
  );
}
