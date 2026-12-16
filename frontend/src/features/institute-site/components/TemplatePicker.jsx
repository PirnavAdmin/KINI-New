import { Check, ExternalLink, Info, Lock, Monitor } from "lucide-react";
import IconSectionCard from "@shared/components/IconSectionCard";
import { websiteTemplatePreviewPath } from "../templates";

/**
 * "Choose Your Default Landing Page" on /register-institute. Shows the backend's list for the chosen plan:
 * designs the plan includes can be selected; the others say which plan unlocks them. One selection only.
 */
export default function TemplatePicker({ data, loading, error, value, onChange, notice, fieldError }) {
  return (
    <IconSectionCard id="tpl" icon={Monitor} title="Choose Your Default Landing Page"
      subtitle="Select a website design for your institute. You can customize it after registration.">
      {notice && (
        <p role="status" className="mb-4 flex items-start gap-2 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900 dark:bg-amber-500/10 dark:text-amber-200">
          <Info className="mt-0.5 h-4 w-4 shrink-0" />{notice}
        </p>
      )}

      {error ? (
        <p className="text-sm text-rose-600">{error}</p>
      ) : loading && !data ? (
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4" aria-label="Loading website designs">
          {[0, 1, 2, 3].map((i) => <div key={i} className="h-72 animate-pulse rounded-2xl bg-slate-100 dark:bg-slate-800" />)}
        </div>
      ) : (
        <div role="radiogroup" aria-labelledby="tpl-h" className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {(data?.templates ?? []).map((t) => {
            const selected = value === t.id;
            const recommended = t.id === data?.defaultTemplate;
            return (
              <div key={t.id}
                className={`group flex flex-col overflow-hidden rounded-2xl border bg-white transition dark:bg-slate-900 ${selected
                  ? "border-amber-400 shadow-[0_10px_30px_-12px_rgba(245,158,11,0.45)] ring-2 ring-amber-400/40"
                  : t.available ? "border-slate-200 hover:-translate-y-0.5 hover:shadow-md dark:border-slate-700" : "border-slate-200 opacity-75 dark:border-slate-700"}`}>
                <div className="relative aspect-[16/11] overflow-hidden bg-slate-100 dark:bg-slate-800">
                  <img src={t.previewImage} alt={`${t.name} website design preview`} width="640" height="440" loading="lazy" decoding="async"
                    className="h-full w-full object-cover object-top transition duration-300 group-hover:scale-[1.02]" />
                  {recommended && <span className="absolute left-0 top-0 rounded-br-xl bg-amber-500 px-2.5 py-1 text-[11px] font-bold text-white shadow-sm">Recommended</span>}
                  {selected && (
                    <span className="absolute right-2 top-2 grid h-6 w-6 place-items-center rounded-full bg-amber-500 text-white shadow ring-2 ring-white" aria-hidden="true">
                      <Check className="h-3.5 w-3.5" strokeWidth={3} />
                    </span>
                  )}
                  {!t.available && <span className="absolute inset-0 grid place-items-center bg-white/55 dark:bg-slate-900/55"><Lock className="h-6 w-6 text-slate-600" aria-hidden="true" /></span>}
                </div>
                <div className="flex flex-1 flex-col p-4">
                  <p className="text-sm font-bold text-slate-900 dark:text-white">{t.name}</p>
                  <p className="mt-1 text-xs leading-5 text-slate-500 dark:text-slate-400">{t.description}</p>
                  {!t.available && <p className="mt-2 text-xs font-semibold text-amber-700 dark:text-amber-300">{t.availableOn ? `Available on ${t.availableOn}` : "Not available on any plan right now"}</p>}
                  <div className="mt-auto grid grid-cols-2 gap-2 pt-4">
                    <a href={websiteTemplatePreviewPath(t.id)} target="_blank" rel="noopener noreferrer" aria-label={`Preview ${t.name} (opens in a new tab)`}
                      className="inline-flex items-center justify-center gap-1.5 rounded-lg border border-slate-300 px-2 py-2 text-xs font-semibold text-slate-700 transition hover:bg-slate-50 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800">
                      Preview <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
                    </a>
                    <button type="button" role="radio" aria-checked={selected} aria-label={`Select ${t.name}`} disabled={!t.available} onClick={() => onChange(t.id)}
                      className={`rounded-lg px-2 py-2 text-xs font-bold transition disabled:cursor-not-allowed disabled:opacity-50 ${selected
                        ? "bg-amber-100 text-amber-800 ring-1 ring-amber-300 dark:bg-amber-500/15 dark:text-amber-200"
                        : "border border-blue-700 text-blue-700 hover:bg-blue-50 dark:border-blue-400 dark:text-blue-300 dark:hover:bg-blue-500/10"}`}>
                      {selected ? "Selected" : "Select"}
                    </button>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}
      {fieldError && <p className="mt-3 text-xs font-medium text-rose-600">{fieldError}</p>}
    </IconSectionCard>
  );
}
