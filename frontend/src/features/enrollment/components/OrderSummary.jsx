import { motion, useReducedMotion } from "framer-motion";
import { FiArrowRight, FiShield, FiMail, FiLayers, FiLoader, FiCheckCircle, FiFileText, FiAlertTriangle } from "react-icons/fi";
import { useThemeContext } from "@features/enrollment/enrollmentTheme";
import { BRAND } from "../theme";

const inr = new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 });

const t = (dark) => ({
  card: dark ? "#0F2E49" : "#FFFFFF",
  border: dark ? "rgba(255,255,255,0.1)" : "#E2E8F0",
  text: dark ? "#F8FAFC" : "#0F172A",
  textSecondary: dark ? "#CBD5E1" : "#475569",
  textMuted: dark ? "#94A3B8" : "#64748B",
  textDim: dark ? "#64748B" : "#94A3B8",
  divider: dark ? "rgba(255,255,255,0.1)" : "#E2E8F0",
  panel: dark ? "#071A2B" : "#FAF9F6",
});

// What happens after payment, as the enrollment workflow actually runs it.
// (Refund windows, lifetime access and certificates are not shown: no course
// record or policy in the app confirms them.)
const nextSteps = (organizationName, demoMode) => [
  { icon: FiShield, text: `${organizationName || "The institute"} reviews your request` },
  { icon: FiLayers, text: "Batch confirmed on approval" },
  { icon: FiMail, text: "Account activation link emailed after approval" },
  ...(demoMode ? [{ icon: FiAlertTriangle, text: "Demo mode: no money is charged" }] : []),
];

const OrderSummary = ({
  courseName = "",
  courseMeta = "",
  organizationName = "",
  courseThumbnail = "",
  originalPrice = 0,
  discountAmount = 0,
  finalPrice = 0,
  couponDiscount = 0,
  isLoading,
  isDisabled,
  ctaLabel = "Continue to Checkout",
  footnote = "By enrolling you agree to our Terms of Service.",
  demoMode = false,
  disabledHint = "",
  onSubmit,
  // [{ id, name, price }] — when more than one course is bought together, each
  // is listed with its price instead of the single-course preview.
  lines = [],
  // The UPI checkout puts its own actions in the main column.
  showCta = true,
  showNextSteps = true,
  children = null,
}) => {
  const { isDark } = useThemeContext();
  const reduceMotion = useReducedMotion();
  const theme = t(isDark);
  const totalSavings = discountAmount + couponDiscount;
  const effectivePrice = finalPrice - couponDiscount;
  const blocked = isDisabled || isLoading;

  return (
    <motion.aside
      aria-label="Order summary"
      initial={reduceMotion ? false : { opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.4 }}
      className="overflow-hidden rounded-2xl"
      style={{
        border: `1px solid ${theme.border}`,
        backgroundColor: theme.card,
        boxShadow: isDark ? "0 4px 24px rgba(0,0,0,0.3)" : "0 18px 40px -24px rgba(19,59,93,0.4)",
      }}
    >
      {/* Header */}
      <div className="flex items-center gap-3 px-5 py-4 sm:px-6" style={{ borderBottom: `1px solid ${theme.divider}` }}>
        <span className="grid h-10 w-10 place-items-center rounded-xl" style={{ backgroundColor: theme.panel }}>
          <FiFileText aria-hidden="true" className="h-5 w-5" style={{ color: isDark ? "#93C5FD" : BRAND.secondary }} />
        </span>
        <h3 className="text-lg font-bold sm:text-xl" style={{ fontFamily: "'Sora', sans-serif", color: theme.text }}>
          Order Summary
        </h3>
      </div>

      <div className="space-y-4 px-5 py-5 sm:px-6">
        {lines.length > 1 ? (
          <ul className="space-y-2.5" aria-label="Courses in this payment">
            <li className="text-xs font-semibold uppercase tracking-wider" style={{ color: theme.textMuted }}>
              {lines.length} courses · one payment
            </li>
            {lines.map((line) => (
              <li key={line.id} className="flex items-center justify-between gap-3 text-sm">
                <span className="min-w-0 truncate font-medium" style={{ color: theme.text }}>{line.name}</span>
                <span className="shrink-0 font-semibold tabular-nums" style={{ color: theme.text }}>{inr.format(line.price)}</span>
              </li>
            ))}
          </ul>
        ) : (
          <div className="flex items-center gap-3">
            <div className="h-14 w-14 shrink-0 overflow-hidden rounded-xl">
              {courseThumbnail ? (
                <img src={courseThumbnail} alt="" className="h-full w-full object-cover" />
              ) : (
                <div aria-hidden="true" className="flex h-full w-full items-center justify-center text-xl font-bold text-white" style={{ background: `linear-gradient(135deg, ${BRAND.secondary}, #5B9BD5)` }}>
                  {String(courseName || "K").trim().charAt(0).toUpperCase()}
                </div>
              )}
            </div>
            <div className="min-w-0">
              <p className="line-clamp-2 text-base font-semibold leading-snug" style={{ color: theme.text }}>{courseName}</p>
              {courseMeta && <p className="mt-0.5 text-sm" style={{ color: theme.textMuted }}>{courseMeta}</p>}
            </div>
          </div>
        )}

        {/* Pricing lines */}
        <dl className="space-y-2.5 border-t pt-4 text-[15px]" style={{ borderColor: theme.divider }}>
          <div className="flex items-center justify-between">
            <dt style={{ color: theme.textSecondary }}>{lines.length > 1 ? "Subtotal" : "Original Price"}</dt>
            <dd className="tabular-nums" style={{ color: theme.textSecondary }}>{inr.format(originalPrice)}</dd>
          </div>
          <div className="flex items-center justify-between">
            <dt style={{ color: theme.textSecondary }}>Discount</dt>
            <dd className="font-semibold tabular-nums" style={{ color: "#0F9F8F" }}>- {inr.format(discountAmount)}</dd>
          </div>
          {couponDiscount > 0 && (
            <div className="flex items-center justify-between">
              <dt style={{ color: theme.textSecondary }}>Coupon Discount</dt>
              <dd className="font-semibold tabular-nums" style={{ color: "#0F9F8F" }}>- {inr.format(couponDiscount)}</dd>
            </div>
          )}
          <div className="flex items-center justify-between">
            <dt style={{ color: theme.textSecondary }}>Taxes</dt>
            <dd style={{ color: theme.textSecondary }}>Included</dd>
          </div>
        </dl>

        <div className="flex items-center justify-between border-t pt-4" style={{ borderColor: theme.divider }}>
          <span className="text-base font-bold sm:text-lg" style={{ color: theme.text }}>Total Payable</span>
          <span className="font-mono text-2xl font-bold tabular-nums sm:text-3xl" style={{ color: theme.text }}>{inr.format(effectivePrice)}</span>
        </div>

        {totalSavings > 0 && (
          <div className="flex items-center gap-2 rounded-xl px-3 py-2" style={{ backgroundColor: "rgba(15,159,143,0.12)" }}>
            <FiCheckCircle aria-hidden="true" className="h-4 w-4 shrink-0" style={{ color: "#0F9F8F" }} />
            <span className="text-xs font-semibold tabular-nums" style={{ color: isDark ? "#5EEAD4" : "#0B7D71" }}>You save {inr.format(totalSavings)}</span>
          </div>
        )}

        {/* What happens next — explanatory milestone timeline (not a live tracker) */}
        {showNextSteps && (
          <div className="rounded-xl px-4 py-4" style={{ backgroundColor: theme.panel }}>
            <p className="mb-3 font-mono text-[11px] font-semibold uppercase tracking-[0.14em]" style={{ color: theme.textMuted }}>
              What happens next
            </p>
            <ol className="relative space-y-3" aria-label="What happens after payment">
              {nextSteps(organizationName, demoMode).map(({ icon: Icon, text }, idx, arr) => (
                <li key={text} className="relative flex items-start gap-3 text-xs sm:text-sm" style={{ color: theme.textSecondary }}>
                  {idx < arr.length - 1 && (
                    <span
                      aria-hidden="true"
                      className="absolute left-[13px] top-7 h-[calc(100%-0.5rem)] w-px"
                      style={{ backgroundColor: theme.divider }}
                    />
                  )}
                  <span
                    className="relative z-10 grid h-7 w-7 shrink-0 place-items-center rounded-full border"
                    style={{
                      backgroundColor: theme.card,
                      borderColor: theme.divider,
                    }}
                  >
                    <Icon aria-hidden="true" className="h-3.5 w-3.5" style={{ color: isDark ? "#F39924" : BRAND.secondary }} />
                  </span>
                  <span className="pt-1 leading-snug">{text}</span>
                </li>
              ))}
            </ol>
          </div>
        )}

        {children}

        {/* CTA */}
        {showCta && <>
        <button
          type="button"
          onClick={onSubmit}
          disabled={blocked}
          className="flex min-h-[48px] w-full items-center justify-center gap-3 rounded-full bg-[#F39924] px-6 py-3.5 text-sm font-semibold text-[#071A2B] transition-colors duration-200 hover:bg-[#fbb454] focus:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-55 motion-reduce:transition-none"
        >
          {isLoading ? (
            <>
              <FiLoader aria-hidden="true" className="h-5 w-5 animate-spin" />
              <span>Processing…</span>
            </>
          ) : (
            <>
              <span>{ctaLabel}</span>
              <FiArrowRight aria-hidden="true" className="h-4 w-4" />
            </>
          )}
        </button>
        {isDisabled && !isLoading && disabledHint && (
          <p className="-mt-1 text-center text-xs" style={{ color: theme.textMuted }}>{disabledHint}</p>
        )}

        <p className="text-center text-xs leading-relaxed" style={{ color: theme.textMuted }}>{footnote}</p>
        </>}
      </div>
    </motion.aside>
  );
};

export default OrderSummary;
