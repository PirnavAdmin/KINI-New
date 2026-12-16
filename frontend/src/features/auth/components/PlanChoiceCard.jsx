import { Building2, CheckCircle2, Crown, Layers, Leaf } from "lucide-react";
import { money } from "@shared/utils/billingFormat";

const PLAN_LOOK = {
  BASIC: { Icon: Leaf, tint: "bg-emerald-50 text-emerald-600 dark:bg-emerald-500/10" },
  PROFESSIONAL: { Icon: Crown, tint: "bg-amber-50 text-amber-500 dark:bg-amber-500/10" },
  ENTERPRISE: { Icon: Building2, tint: "bg-blue-50 text-blue-700 dark:bg-blue-500/10 dark:text-blue-300" },
};
const DEFAULT_LOOK = { Icon: Layers, tint: "bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-300" };

const limitLine = (value, one, many) =>
  value === null || value === undefined ? `Unlimited ${many}`
    : Number(value) === 1 ? `1 ${one}` : `Up to ${Number(value).toLocaleString("en-IN")} ${many}`;

/** Price shown for the chosen billing cycle (the server still prices the order). */
const priceFor = (plan, cycle) => {
  if (cycle === "Annual") {
    const year = plan.annualPrice > 0 ? plan.annualPrice : plan.monthlyPrice * 12;
    return { amount: money(year, plan.currency), unit: "/ year", note: `≈ ${money(Math.round(year / 12), plan.currency)} / month` };
  }
  if (cycle === "Trial") return { amount: money(plan.monthlyPrice, plan.currency), unit: "/ month", note: `${plan.trialDays}-day free trial first` };
  return { amount: money(plan.monthlyPrice, plan.currency), unit: "/ month", note: "" };
};

/** One selectable plan on /register-institute (radio semantics; the whole card is the control). */
export default function PlanChoiceCard({ plan, cycle, selected, popular, onSelect }) {
  const { Icon, tint } = PLAN_LOOK[String(plan.code || "").toUpperCase()] || DEFAULT_LOOK;
  const price = priceFor(plan, cycle);
  const lines = [limitLine(plan.maxStudents, "student", "students"), limitLine(plan.maxBranches, "branch", "branches"), ...(plan.features ?? [])];

  return (
    <label className={`relative flex cursor-pointer flex-col rounded-2xl border p-5 transition focus-within:ring-2 focus-within:ring-blue-500/40 ${selected
      ? "border-blue-600 bg-gradient-to-b from-indigo-50 to-white shadow-[0_14px_30px_-16px_rgba(37,99,235,0.55)] ring-1 ring-blue-600 dark:from-blue-500/10 dark:to-slate-900"
      : popular ? "border-violet-200 bg-gradient-to-b from-violet-50/60 to-white hover:border-violet-300 dark:border-violet-500/30 dark:from-violet-500/5 dark:to-slate-900"
        : "border-slate-200 bg-white hover:border-slate-300 hover:shadow-sm dark:border-slate-700 dark:bg-slate-900"}`}>
      <input type="radio" name="plan" className="sr-only" checked={selected} onChange={onSelect} />
      {popular && (
        <span className="absolute -top-3 right-4 rounded-full bg-gradient-to-r from-violet-600 to-fuchsia-500 px-2.5 py-1 text-[11px] font-bold text-white shadow">Most Popular</span>
      )}

      <div className="flex items-center gap-2.5">
        <span className={`grid h-9 w-9 place-items-center rounded-lg ${tint}`}>
          <Icon className="h-5 w-5" aria-hidden="true" />
        </span>
        <p className="text-lg font-bold text-[#0B1F4D] dark:text-white">{plan.name}</p>
      </div>

      <p className="mt-4 flex items-baseline gap-1.5">
        <span className="text-3xl font-extrabold tracking-tight text-[#0B1F4D] tabular-nums dark:text-white">{price.amount}</span>
        <span className="text-sm font-medium text-slate-500">{price.unit}</span>
      </p>
      <p className="mt-0.5 min-h-4 text-xs font-medium text-emerald-700 dark:text-emerald-300">{price.note}</p>

      <ul className="mt-4 flex-1 space-y-2.5">
        {lines.map((line) => (
          <li key={line} className="flex items-start gap-2 text-sm text-slate-700 dark:text-slate-300">
            <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-emerald-500" aria-hidden="true" />{line}
          </li>
        ))}
      </ul>

      <span aria-hidden="true" className={`mt-6 flex h-11 items-center justify-center rounded-xl text-sm font-bold transition ${selected
        ? "bg-gradient-to-r from-blue-800 to-blue-600 text-white shadow-md"
        : "border border-blue-800 text-blue-800 hover:bg-blue-50 dark:border-blue-400 dark:text-blue-300 dark:hover:bg-blue-500/10"}`}>
        {selected ? `${plan.name} selected` : `Choose ${plan.name}`}
      </span>
    </label>
  );
}
