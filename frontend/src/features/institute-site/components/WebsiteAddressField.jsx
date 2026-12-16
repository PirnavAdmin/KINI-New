import { useEffect, useState } from "react";
import { CheckCircle2, Crown, Link2, Loader2, XCircle } from "lucide-react";
import IconSectionCard from "@shared/components/IconSectionCard";
import { siteAddressApi } from "@shared/services/instituteSiteApi";
import { addressProblem } from "../siteAddress";

/**
 * Phase 6D (decision D3): the institute's website address, chosen at registration. Suggested from the
 * institute name until the owner edits it; availability is checked as they type (the server checks again
 * on submit, including reserved words). The website itself stays unpublished until the institute publishes it.
 */
export default function WebsiteAddressField({ value, onChange, error }) {
  // The last answer from the server, kept with the address it was for; anything else is "checking".
  const [checked, setChecked] = useState({ address: "", result: null });
  const local = value ? addressProblem(value) : null;

  useEffect(() => {
    if (!value || addressProblem(value)) return undefined;
    let alive = true;
    const timer = setTimeout(() => {
      siteAddressApi.check(value).then(
        (result) => { if (alive) setChecked({ address: value, result }); },
        () => { if (alive) setChecked({ address: value, result: { available: null } }); });   // the server checks again on submit
    }, 400);
    return () => { alive = false; clearTimeout(timer); };
  }, [value]);

  const result = checked.address === value ? checked.result : null;
  const status = !value ? null : local ? { tone: "bad", text: local }
    : !result ? { tone: "busy", text: "Checking…" }
    : result.available === true ? { tone: "good", text: "Available" }
    : result.available === false ? { tone: "bad", text: result.message || "Not available." }
    : null;
  const shown = error && !(status?.tone === "good") ? { tone: "bad", text: error } : status;
  const origin = typeof window === "undefined" ? "" : window.location.host;

  return (
    <IconSectionCard id="addr" icon={Link2} title="Your Website Address"
      subtitle="Where students will find your institute. It goes live only after your institute is approved and you publish your website.">
      <div className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,20rem)] lg:items-start">
        <div>
          <label className="flex h-12 items-stretch overflow-hidden rounded-xl border border-slate-300 bg-white text-sm shadow-sm transition focus-within:border-blue-500 focus-within:ring-2 focus-within:ring-blue-500/20 dark:border-slate-700 dark:bg-slate-950">
            <span className="flex items-center border-r border-slate-200 bg-slate-50 px-3.5 font-medium text-slate-600 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-300">
              <span>https://<span className="hidden sm:inline">{origin}</span>/institute/</span>
            </span>
            <input value={value} maxLength={30} autoComplete="off" spellCheck={false} aria-label="Website address" aria-invalid={shown?.tone === "bad"}
              aria-describedby="addr-status addr-help" placeholder="your-institute"
              onChange={(e) => onChange(e.target.value.toLowerCase().replace(/\s+/g, "-"))}
              className="min-w-0 flex-1 bg-transparent px-3.5 font-semibold text-slate-900 outline-none placeholder:font-normal placeholder:text-slate-400 dark:text-white" />
          </label>

          <div id="addr-status" aria-live="polite" className="mt-2 min-h-5 text-xs font-medium">
            {shown?.tone === "good" && <span className="inline-flex items-center gap-1 text-emerald-600"><CheckCircle2 className="h-3.5 w-3.5" /> {shown.text}</span>}
            {shown?.tone === "busy" && <span className="inline-flex items-center gap-1 text-slate-500"><Loader2 className="h-3.5 w-3.5 animate-spin" /> {shown.text}</span>}
            {shown?.tone === "bad" && <span className="inline-flex items-center gap-1 text-rose-600"><XCircle className="h-3.5 w-3.5" /> {shown.text}</span>}
            {result?.available === false && result.suggestion && (
              <button type="button" onClick={() => onChange(result.suggestion)} className="ml-2 font-semibold text-blue-600 hover:underline">Use {result.suggestion}</button>
            )}
          </div>
          <p id="addr-help" className="mt-1 text-xs text-slate-500">3 to 30 lowercase letters, numbers or hyphens. To change it later, contact Kini EduHub support; the old address will keep working.</p>
        </div>

        <div className="flex items-start gap-3 rounded-xl border border-amber-200/70 bg-amber-50/70 p-4 dark:border-amber-500/20 dark:bg-amber-500/10">
          <Crown className="mt-0.5 h-5 w-5 shrink-0 text-amber-500" aria-hidden="true" />
          <div>
            <p className="text-sm font-semibold text-slate-800 dark:text-slate-100">Want your own domain (e.g., www.yourinstitute.com)?</p>
            <p className="mt-0.5 text-xs text-slate-600 dark:text-slate-300">Custom domains are coming soon to the Professional and Enterprise plans.</p>
          </div>
        </div>
      </div>
    </IconSectionCard>
  );
}
