import { useEffect, useRef, useState } from "react";
import { useThemeContext } from "@landing-shared/context/ThemeContext";

// Logos load only from this site (public/). A company without an approved local logo file shows its
// name as a wordmark; to show a logo, add the file under public/assets/ and set its url.
const LOGOS = [
  {
    name: "IBM",
    url: null,
  },
  {
    name: "WIPRO",
    url: null,
  },
  {
    name: "DELOITTE",
    url: null,
  },
  {
    name: "MISTI MINDS",
    url: null,
  },
  {
    name: "HONEYWELL",
    url: null,
  },
  {
    name: "Pirnav Software Solutions",
    url: "/assets/pirnav-logo.png",
  },
];

function LogoItem({ logo, isDark }) {
  const [failed, setFailed] = useState(false);

  return (
    // Spacing sits inside each item (pr-4), not between them, so every copy of the list is exactly the
    // same width and translateX(-50%) lands on an identical frame: no jump at the loop point.
    <div className="shrink-0 pr-4">
    <div
      className={`flex h-12 shrink-0 items-center justify-center rounded-xl border px-6 transition-colors ${
        isDark
          ? "border-white/10 bg-white/[0.04] text-slate-200"
          : "border-[#E2E8F0] bg-white text-[#133B5D]"
      }`}
    >
      {logo.url && !failed ? (
        <img
          src={logo.url}
          alt={logo.name}
          loading="lazy"
          decoding="async"
          onError={() => setFailed(true)}
          className={`h-6 w-auto max-w-[130px] object-contain ${
            isDark ? "brightness-0 invert opacity-85" : "opacity-90"
          }`}
        />
      ) : (
        <span className="whitespace-nowrap font-mono text-xs font-semibold uppercase tracking-[0.16em]">
          {logo.name}
        </span>
      )}
    </div>
    </div>
  );
}

/**
 * How many copies of the logo list one half of the track needs to be at least as wide as the visible
 * strip, so no blank space ever scrolls into view. Re-measured when the strip resizes or a logo loads.
 */
function useCopiesToFill(containerRef, setRef) {
  const [copies, setCopies] = useState(1);
  useEffect(() => {
    const container = containerRef.current;
    const set = setRef.current;
    if (!container || !set || typeof ResizeObserver === "undefined") return undefined;
    const observer = new ResizeObserver(() => {
      const setWidth = set.offsetWidth;
      if (!setWidth) return;
      setCopies(Math.max(1, Math.ceil(container.clientWidth / setWidth)));
    });
    observer.observe(container);
    observer.observe(set);
    return () => observer.disconnect();
  }, [containerRef, setRef]);
  return copies;
}

export default function TrustedCompanies() {
  const { isDark } = useThemeContext();
  const stripRef = useRef(null);
  const firstSetRef = useRef(null);
  const copies = useCopiesToFill(stripRef, firstSetRef);

  return (
    <section
      aria-label="Trusted Companies"
      className={`border-y py-10 transition-colors ${
        isDark
          ? "border-white/10 bg-[#0B2237] text-white"
          : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div className="mx-auto max-w-[1400px] px-4 sm:px-6 lg:px-8">
        <p
          className={`text-center font-mono text-xs font-medium uppercase tracking-[0.18em] ${
            isDark ? "text-slate-400" : "text-[#475569]"
          }`}
        >
          Trusted by learners &amp; teams across leading organizations
        </p>

        <div ref={stripRef} className="marquee-group relative mt-6 overflow-hidden" tabIndex={0} aria-label="Company logos">
          {/* Soft edge fades matching the section background */}
          <div
            aria-hidden="true"
            className={`pointer-events-none absolute inset-y-0 left-0 z-10 w-12 sm:w-20 bg-gradient-to-r ${
              isDark ? "from-[#0B2237] to-transparent" : "from-[#FAF9F6] to-transparent"
            }`}
          />
          <div
            aria-hidden="true"
            className={`pointer-events-none absolute inset-y-0 right-0 z-10 w-12 sm:w-20 bg-gradient-to-l ${
              isDark ? "from-[#0B2237] to-transparent" : "from-[#FAF9F6] to-transparent"
            }`}
          />

          {/* Two identical halves; the track moves by exactly one half (-50%) and starts over seamlessly.
              Each half repeats the list enough times to cover the strip. Only the very first list is read
              by screen readers; every other copy is decorative. */}
          <div className="animate-kini-marquee items-center">
            {[0, 1].map((half) => (
              <div key={half} className="flex shrink-0 items-center">
                {Array.from({ length: copies }, (_, copy) => {
                  const isFirst = half === 0 && copy === 0;
                  return (
                    <div
                      key={copy}
                      ref={isFirst ? firstSetRef : undefined}
                      aria-hidden={isFirst ? undefined : "true"}
                      className={`flex shrink-0 items-center ${isFirst ? "" : "kini-marquee-copy"}`}
                    >
                      {LOGOS.map((logo) => (
                        <LogoItem key={`${half}-${copy}-${logo.name}`} logo={logo} isDark={isDark} />
                      ))}
                    </div>
                  );
                })}
              </div>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
