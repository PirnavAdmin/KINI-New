import { Check, School } from "lucide-react";

const STEPS = ["Institute Details", "Choose Plan", "Website & Payment"];
// The illustration ships with its own light backdrop; fade its edges so it melts into the hero gradient.
const FADE_EDGES = "radial-gradient(ellipse 72% 70% at 50% 50%, #000 62%, transparent 100%)";

/** Hero for /register-institute: title, 3-step progress and the PIRNAV dashboard illustration. */
export default function RegisterInstituteHero({ step = 1 }) {
  return (
    <section className="relative overflow-hidden bg-gradient-to-br from-indigo-50 via-blue-50/70 to-slate-50 dark:from-slate-900 dark:via-slate-900 dark:to-slate-950">
      <div aria-hidden="true" className="pointer-events-none absolute -right-24 -top-24 h-80 w-80 rounded-full bg-blue-200/40 blur-3xl dark:bg-blue-500/10" />
      <div className="relative mx-auto grid max-w-6xl items-center gap-6 px-4 pb-24 pt-10 sm:px-6 md:grid-cols-[minmax(0,1fr)_minmax(0,24rem)] lg:grid-cols-[minmax(0,1fr)_minmax(0,30rem)] lg:pt-12">
        <div>
          <p className="inline-flex items-center gap-2 rounded-full bg-violet-100/80 px-3 py-1 text-xs font-semibold text-violet-700 ring-1 ring-violet-200 dark:bg-violet-500/10 dark:text-violet-200 dark:ring-violet-500/20">
            <School className="h-3.5 w-3.5" aria-hidden="true" /> For Training Institutes
          </p>
          <h1 className="mt-4 text-3xl font-extrabold tracking-tight text-[#0B1F4D] sm:text-4xl lg:text-[2.75rem] lg:leading-tight dark:text-white">
            Register Your Institute
          </h1>
          <p className="mt-3 max-w-xl text-base text-slate-600 dark:text-slate-300">
            Run your courses, batches, mentors, students and fees on Kini EduHub.
          </p>

          <ol className="mt-8 flex max-w-lg items-start" aria-label={`Registration progress: step ${step} of ${STEPS.length}`}>
            {STEPS.map((label, i) => {
              const n = i + 1;
              const done = n < step;
              const current = n === step;
              return (
                <li key={label} className="relative flex flex-1 flex-col items-center text-center" aria-current={current ? "step" : undefined}>
                  {i > 0 && (
                    <span aria-hidden="true" className={`absolute right-1/2 top-[18px] h-0.5 w-full -translate-y-1/2 ${n <= step ? "bg-blue-600" : "bg-slate-300 dark:bg-slate-700"}`} />
                  )}
                  <span className={`relative z-10 grid h-9 w-9 place-items-center rounded-full text-sm font-bold transition ${
                    done ? "bg-blue-600 text-white"
                      : current ? "bg-blue-600 text-white ring-4 ring-blue-200 dark:ring-blue-500/30"
                        : "border-2 border-slate-300 bg-white text-slate-600 dark:border-slate-600 dark:bg-slate-900 dark:text-slate-300"}`}>
                    {done ? <Check className="h-4 w-4" strokeWidth={3} aria-label="done" /> : n}
                  </span>
                  <span className={`mt-2 text-xs font-semibold sm:text-sm ${current ? "text-blue-700 dark:text-blue-300" : "text-slate-600 dark:text-slate-400"}`}>{label}</span>
                </li>
              );
            })}
          </ol>
        </div>

        <img src="/platform/register-institute-hero.webp" alt="Kini EduHub dashboard on a laptop showing students, batches, courses and fee collection"
          width="1505" height="1045" fetchPriority="high" decoding="async"
          style={{ WebkitMaskImage: FADE_EDGES, maskImage: FADE_EDGES }}
          className="mx-auto hidden w-full max-w-md sm:block md:max-w-none dark:opacity-90" />
      </div>
    </section>
  );
}
