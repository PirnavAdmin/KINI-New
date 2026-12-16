import { useEffect, useMemo, useRef, useState } from "react";
import { AlertCircle, ArrowRight, Building2, CheckCircle2, Layers, Loader2, Sparkles } from "lucide-react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { ROUTES } from "@shared/constants/routeConstants";
import { EMPTY_ORGANIZATION, lifecycleError, publicOrganizationApi, validateOrganization } from "@shared/services/organizationLifecycleApi";
import { checkoutKeyStore, publicSubscriptionApi } from "@shared/services/subscriptionBillingApi";
import OrganizationDetailsFields from "@shared/components/OrganizationDetailsFields";
import PublicBillingShell from "@features/subscription/components/PublicBillingShell";
import { LoadingPanel } from "@shared/components/billing/BillingUi";
import { money } from "@shared/utils/billingFormat";
import { websiteTemplatesApi } from "@shared/services/websiteTemplatesApi";
import TemplatePicker from "@features/institute-site/components/TemplatePicker";
import WebsiteAddressField from "@features/institute-site/components/WebsiteAddressField";
import { addressProblem, suggestAddress } from "@features/institute-site/siteAddress";
import IconSectionCard from "@shared/components/IconSectionCard";
import RegisterInstituteHero from "../components/RegisterInstituteHero";
import PlanChoiceCard from "../components/PlanChoiceCard";

/**
 * Typed details survive a refresh or going back: kept in sessionStorage (this tab only, cleared after a
 * successful submit), never in the URL. Plan, cycle and website design are in the URL (no personal data).
 */
const DRAFT_KEY = "kini.registerInstitute.draft";
const readDraft = () => {
  try {
    const draft = JSON.parse(sessionStorage.getItem(DRAFT_KEY) || "null");
    return draft && typeof draft === "object" ? { ...EMPTY_ORGANIZATION, ...draft } : EMPTY_ORGANIZATION;
  } catch {
    return EMPTY_ORGANIZATION;
  }
};
const clearDraft = () => { try { sessionStorage.removeItem(DRAFT_KEY); } catch { /* storage unavailable */ } };

/**
 * Public "Register your institute": institute details → plan and billing → checkout.
 * Paid plans continue to payment (Kini EduHub UPI); trials wait for Super Admin approval.
 * The server prices the order; nothing here decides what is charged.
 * Without any published plan it falls back to a plain registration for review.
 */
export default function RegisterInstitute() {
  const navigate = useNavigate();
  const [params, setParams] = useSearchParams();
  const [form, setForm] = useState(readDraft);
  const [errors, setErrors] = useState({});
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);
  const [done, setDone] = useState(false);
  const [catalog, setCatalog] = useState({ loading: true, plans: [], paymentsAvailable: false });
  const [planId, setPlanId] = useState(params.get("plan") || "");
  const [cycle, setCycle] = useState(params.get("cycle") || "Monthly");
  const [templateId, setTemplateId] = useState(params.get("template") || "");
  // `forPlan` says which plan the loaded list belongs to; the list is "loading" until it matches the chosen plan.
  const [templates, setTemplates] = useState({ forPlan: null, data: null, error: "" });
  const [templateNotice, setTemplateNotice] = useState("");
  const templateRef = useRef(templateId);
  useEffect(() => { templateRef.current = templateId; }, [templateId]);

  useEffect(() => {
    try { sessionStorage.setItem(DRAFT_KEY, JSON.stringify(form)); } catch { /* storage unavailable */ }
  }, [form]);

  // Keep plan, cycle and design in the URL so back/refresh return to the same choices.
  useEffect(() => {
    const next = new URLSearchParams(params);
    const put = (key, value) => (value ? next.set(key, value) : next.delete(key));
    put("plan", planId);
    put("cycle", cycle);
    put("template", templateId);
    if (next.toString() !== params.toString()) setParams(next, { replace: true });
  }, [planId, cycle, templateId, params, setParams]);

  useEffect(() => {
    publicSubscriptionApi.plans().then((d) => setCatalog({ loading: false, plans: d?.plans ?? [], paymentsAvailable: Boolean(d?.paymentsAvailable) }),
      () => setCatalog({ loading: false, plans: [], paymentsAvailable: false }));
  }, []);

  const plan = useMemo(() => catalog.plans.find((p) => String(p.planId) === String(planId)), [catalog.plans, planId]);
  const planKey = plan?.planId;

  // Designs the chosen plan includes (decided by the backend). A choice the new plan doesn't include is
  // replaced by the plan's default, with a visible note, never kept silently.
  useEffect(() => {
    if (!planKey) return undefined;
    let alive = true;
    websiteTemplatesApi.forPlan(planKey).then((data) => {
      if (!alive) return;
      setTemplates({ forPlan: planKey, data, error: "" });
      const current = templateRef.current;
      if (current && data.templates.some((t) => t.id === current && t.available)) {
        setTemplateNotice("");
        return;
      }
      const fallback = data.defaultTemplate || "";
      const was = data.templates.find((t) => t.id === current);
      const now = data.templates.find((t) => t.id === fallback);
      setTemplateNotice(current
        ? `${was?.name ?? "The design you chose"} isn't included in ${data.planName}, so ${now?.name ?? "no design"} is selected instead.`
        : "");
      setTemplateId(fallback);
    }, (error) => {
      if (alive) setTemplates({ forPlan: planKey, data: null, error: lifecycleError(error, "Website designs couldn't load. Please try again.").message });
    });
    return () => { alive = false; };
  }, [planKey]);
  const withPlans = catalog.plans.length > 0;
  const anyTrial = plan ? plan.trialDays > 0 : catalog.plans.some((p) => p.trialDays > 0);
  const cycles = [...(catalog.paymentsAvailable ? ["Monthly", "Annual"] : []), ...(anyTrial ? ["Trial"] : [])];
  const effectiveCycle = cycles.includes(cycle) ? cycle : cycles[0];
  // Suggested from the institute name until the owner types their own (then theirs is kept, even if empty).
  const websiteAddress = form.websiteAddress ?? suggestAddress(form.organizationName);
  // Best annual saving across the catalogue, for the "Save x%" tag (display only; the server prices the order).
  const annualSave = Math.max(0, ...catalog.plans.map((p) => (p.annualPrice > 0 && p.monthlyPrice > 0 ? Math.round((1 - p.annualPrice / (p.monthlyPrice * 12)) * 100) : 0)));
  const popularId = catalog.plans.find((p) => String(p.code).toUpperCase() === "PROFESSIONAL")?.planId;
  const detailsDone = Object.keys(validateOrganization(form)).length === 0;
  const step = !detailsDone ? 1 : !plan ? 2 : 3;
  const listPrice = !plan ? 0 : effectiveCycle === "Annual" ? (plan.annualPrice > 0 ? plan.annualPrice : plan.monthlyPrice * 12) : effectiveCycle === "Monthly" ? plan.monthlyPrice : 0;

  const submit = async (event) => {
    event.preventDefault();
    const found = validateOrganization(form);
    if (withPlans && !plan) found.planId = "Choose a plan.";
    if (withPlans && plan && !effectiveCycle) found.planId = "This plan can't be bought online yet.";
    if (withPlans && plan && !templateId) found.websiteTemplate = "Choose a website design for your institute.";
    if (!websiteAddress) found.websiteAddress = "Choose a website address for your institute.";
    else if (addressProblem(websiteAddress)) found.websiteAddress = addressProblem(websiteAddress);
    setErrors(found);
    if (Object.keys(found).length || loading) return;
    setLoading(true);
    setMessage("");
    try {
      if (!withPlans) {
        await publicOrganizationApi.register({ ...form, websiteAddress });
        clearDraft();
        setDone(true);
        return;
      }
      const result = await publicSubscriptionApi.start({ ...form, websiteAddress, planId: plan.planId, billingCycle: effectiveCycle, websiteTemplate: templateId });
      checkoutKeyStore.save(result.checkoutKey);
      clearDraft();
      navigate(effectiveCycle === "Trial" ? ROUTES.SUBSCRIPTION.STATUS : ROUTES.SUBSCRIPTION.CHECKOUT);
    } catch (error) {
      const { message: text, fieldErrors } = lifecycleError(error, "We couldn't submit your registration. Please try again.");
      setErrors(fieldErrors);
      setMessage(text);
    } finally {
      setLoading(false);
    }
  };

  if (done) {
    return (
      <PublicBillingShell title="Registration received" description="We'll review your details and email you once your institute is approved.">
        <div className="mx-auto max-w-md rounded-2xl border border-emerald-200 bg-emerald-50 p-5 text-center dark:border-emerald-500/20 dark:bg-emerald-500/10">
          <CheckCircle2 className="mx-auto h-10 w-10 text-emerald-500" />
          <p className="mt-3 text-sm font-semibold text-emerald-800 dark:text-emerald-200">Thank you, {form.ownerName.split(" ")[0] || "there"}.</p>
          <p className="mt-1 text-xs leading-5 text-emerald-900/80 dark:text-emerald-200/80">The approval email goes to {form.email}, with a link to set your password.</p>
        </div>
      </PublicBillingShell>
    );
  }

  const cycleLabel = (c) => (c === "Trial" ? `${plan?.trialDays || catalog.plans.find((p) => p.trialDays > 0)?.trialDays || ""}-day trial` : c);

  return (
    <PublicBillingShell wide hero={<RegisterInstituteHero step={step} />}>
      <form onSubmit={submit} className="relative -mt-16 space-y-6" noValidate>
        <IconSectionCard id="details" icon={Building2} title="Institute Details" subtitle="Tell us about your institute.">
          <OrganizationDetailsFields value={form} onChange={(next) => { setForm(next); setMessage(""); }} errors={errors} />
        </IconSectionCard>

        {catalog.loading ? <LoadingPanel text="Loading plans…" /> : withPlans && (
          <IconSectionCard id="plan" icon={Layers} title="Choose Your Plan" subtitle="Select a subscription plan that fits your institute."
            actions={cycles.length > 0 && (
              <div role="radiogroup" aria-label="Billing" className="inline-flex flex-wrap items-center gap-1 rounded-2xl border sm:rounded-full border-slate-200 bg-slate-50 p-1 dark:border-slate-700 dark:bg-slate-800">
                {cycles.map((c) => (
                  <label key={c} className={`flex cursor-pointer items-center gap-1.5 rounded-full px-4 py-1.5 text-sm font-semibold transition focus-within:ring-2 focus-within:ring-blue-500/40 ${effectiveCycle === c
                    ? "bg-blue-700 text-white shadow" : "text-slate-700 hover:bg-white dark:text-slate-200 dark:hover:bg-slate-700"}`}>
                    <input type="radio" name="cycle" className="sr-only" checked={effectiveCycle === c} onChange={() => setCycle(c)} />
                    {c === "Trial" && <Sparkles className="h-3.5 w-3.5 text-amber-400" aria-hidden="true" />}
                    {cycleLabel(c)}
                    {c === "Annual" && annualSave > 0 && (
                      <span className={`rounded-full px-1.5 py-0.5 text-[11px] font-bold ${effectiveCycle === c ? "bg-white/20 text-white" : "bg-emerald-100 text-emerald-700 dark:bg-emerald-500/15 dark:text-emerald-300"}`}>Save {annualSave}%</span>
                    )}
                  </label>
                ))}
              </div>
            )}>
            <div role="radiogroup" aria-label="Plan" className="grid gap-5 pt-2 md:grid-cols-3">
              {catalog.plans.map((p) => (
                <PlanChoiceCard key={p.planId} plan={p} cycle={effectiveCycle} selected={String(planId) === String(p.planId)} popular={p.planId === popularId}
                  onSelect={() => { setPlanId(String(p.planId)); setErrors((e) => ({ ...e, planId: undefined })); }} />
              ))}
            </div>
            {!catalog.paymentsAvailable && <p className="mt-3 text-xs text-slate-500">Online payment isn't available yet; you can start with the free trial.</p>}
            {plan && (
              <div className="mt-5 flex items-start gap-2.5 rounded-xl bg-slate-50 px-4 py-3 text-sm text-slate-700 dark:bg-slate-800/60 dark:text-slate-200">
                <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-blue-600" aria-hidden="true" />
                {effectiveCycle === "Trial" ? (
                  <p><strong>{plan.name}</strong> free for {plan.trialDays} days. No payment now; it starts when Kini EduHub approves your institute.</p>
                ) : (
                  <p><strong>{plan.name}</strong>, {String(effectiveCycle).toLowerCase()}: {money(listPrice, plan.currency)}{plan.discountPercent > 0 ? ` less ${plan.discountPercent}%` : ""}. The exact total (including any tax) is shown on the next step.</p>
                )}
              </div>
            )}
            {errors.planId && <p className="mt-2 text-xs font-medium text-rose-600">{errors.planId}</p>}
          </IconSectionCard>
        )}

        {withPlans && plan && (
          <TemplatePicker data={templates.forPlan === planKey ? templates.data : null} loading={templates.forPlan !== planKey}
            error={templates.forPlan === planKey ? templates.error : ""} value={templateId}
            notice={templateNotice} fieldError={errors.websiteTemplate}
            onChange={(id) => { setTemplateId(id); setTemplateNotice(""); setErrors((e) => ({ ...e, websiteTemplate: undefined })); }} />
        )}

        {!catalog.loading && (
          <WebsiteAddressField value={websiteAddress} error={errors.websiteAddress}
            onChange={(next) => { setForm((f) => ({ ...f, websiteAddress: next })); setErrors((e) => ({ ...e, websiteAddress: undefined })); setMessage(""); }} />
        )}

        {message && <p role="alert" className="flex items-start gap-1.5 text-sm font-medium text-red-600 dark:text-red-400"><AlertCircle className="mt-0.5 h-4 w-4 shrink-0" />{message}</p>}

        <button type="submit" disabled={loading || catalog.loading}
          className="flex h-13 w-full items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-[#0B2A8A] via-blue-800 to-blue-700 py-3.5 text-base font-bold text-white shadow-[0_12px_24px_-12px_rgba(29,78,216,0.8)] transition hover:brightness-110 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50">
          {loading ? <><Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" /> Submitting…</> : <>{!withPlans ? "Submit for approval" : effectiveCycle === "Trial" ? "Request free trial" : "Continue to Payment"} <ArrowRight size={18} aria-hidden="true" /></>}
        </button>
        <p className="text-center text-sm text-slate-500">Already registered? <Link to={ROUTES.SUBSCRIPTION.STATUS} className="font-semibold text-blue-700 hover:underline dark:text-blue-300">Check status</Link> or <Link to={ROUTES.AUTH.LOGIN} className="font-semibold text-blue-700 hover:underline dark:text-cyan-400">Sign in</Link></p>
      </form>
    </PublicBillingShell>
  );
}
