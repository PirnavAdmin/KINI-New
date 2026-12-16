/**
 * White form section with an icon tile, title and subtitle (Register Institute design).
 * `actions` sits at the right of the heading row (e.g. a billing toggle or a link).
 */
export default function IconSectionCard({ id, icon: Icon, title, subtitle, actions, children, className = "" }) {
  const headingId = id ? `${id}-h` : undefined;
  return (
    <section aria-labelledby={headingId}
      className={`rounded-2xl border border-slate-200/80 bg-white p-5 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_8px_24px_-12px_rgba(15,23,42,0.10)] sm:p-7 dark:border-slate-800 dark:bg-slate-900 ${className}`}>
      <div className="mb-5 flex flex-wrap items-start justify-between gap-3">
        <div className="flex min-w-0 items-start gap-3.5">
          {Icon && (
            <span className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-blue-50 text-blue-700 ring-1 ring-blue-100 dark:bg-blue-500/10 dark:text-blue-300 dark:ring-blue-500/20">
              <Icon className="h-5 w-5" aria-hidden="true" />
            </span>
          )}
          <div className="min-w-0">
            <h2 id={headingId} className="text-lg font-bold tracking-tight text-[#0B1F4D] dark:text-white">{title}</h2>
            {subtitle && <p className="mt-0.5 text-sm text-slate-500 dark:text-slate-400">{subtitle}</p>}
          </div>
        </div>
        {actions && <div className="flex w-full min-w-0 items-center sm:w-auto sm:shrink-0">{actions}</div>}
      </div>
      {children}
    </section>
  );
}
