import { useCallback, useEffect, useRef, useState } from "react";
import { useLocation } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { MessageCircle, Sparkles, X } from "lucide-react";
import { FaWhatsapp } from "react-icons/fa6";

const EASE = [0.22, 1, 0.36, 1];
const LAUNCHER_SIZE = 48;
const PROBE_STEPS = 5;
const LIFT_STEP = 56;
const MAX_LIFT = 448;
const FORM_SELECTOR = 'input,select,textarea,[role="slider"],[role="combobox"]';
// The launcher of whichever assistant the page has (App > ChatBot): the institute's public assistant for
// visitors, the Copilot for signed-in learners, or the original assistant. landing/index.css hides them here.
const ASSISTANT_LAUNCHER_SELECTOR =
  'button[aria-label^="Chat with "][aria-expanded],button[aria-label^="Open "][aria-label*="Assistant" i][aria-expanded],button[aria-label^="Open "][aria-label*="Copilot" i][aria-expanded]';
const ASSISTANT_PANEL_SELECTOR =
  '[role="dialog"][aria-label$=" chat"],[role="dialog"][aria-label*="Assistant" i],[role="dialog"][aria-label*="Copilot" i]';
const COMPACT_ACTION_SELECTOR = 'a[href],button,summary,[role="button"],[role="tab"]';

function getInsets() {
  const width = window.innerWidth;
  if (width >= 1024) return { right: 24, bottom: 24 };
  if (width >= 640) return { right: 20, bottom: 18 };
  return { right: 16, bottom: 16 };
}

function getSlotRect(lift) {
  const doc = document.documentElement;
  const { right, bottom } = getInsets();
  const x = doc.clientWidth - right - LAUNCHER_SIZE;
  const y = window.innerHeight - bottom - LAUNCHER_SIZE - lift;
  return { x, y, right: x + LAUNCHER_SIZE, bottom: y + LAUNCHER_SIZE };
}

function getCandidateLifts() {
  const { bottom } = getInsets();
  const maxAllowed = Math.min(MAX_LIFT, Math.max(0, window.innerHeight - bottom - LAUNCHER_SIZE - 84));
  const lifts = [];
  for (let lift = 0; lift <= maxAllowed; lift += LIFT_STEP) {
    lifts.push(lift);
  }
  return lifts.length ? lifts : [0];
}

function rectsOverlap(a, b) {
  return a.x < b.right && a.right > b.x && a.y < b.bottom && a.bottom > b.y;
}

// True when no form control or interactive element up to `maxActionHeight` sits
// under the right-edge candidate slot at `lift` px above baseline.
function liftIsFree(lift, root, maxActionHeight) {
  const doc = document.documentElement;
  const rect = getSlotRect(lift);
  if (rect.y < 72) return false;

  const minX = Math.max(0, rect.x - 6);
  const maxX = Math.min(doc.clientWidth - 1, rect.right + 6);
  const minY = Math.max(0, rect.y - 6);
  const maxY = Math.min(window.innerHeight - 1, rect.bottom + 6);
  const stepX = (maxX - minX) / (PROBE_STEPS - 1);
  const stepY = (maxY - minY) / (PROBE_STEPS - 1);

  for (let i = 0; i < PROBE_STEPS; i += 1) {
    for (let j = 0; j < PROBE_STEPS; j += 1) {
      const stack = document.elementsFromPoint(minX + i * stepX, minY + j * stepY);
      const below = stack.find((el) => !root.contains(el));
      if (!below) continue;

      const formControl = below.closest?.(FORM_SELECTOR);
      if (formControl && !root.contains(formControl)) return false;

      const actionControl = below.closest?.(COMPACT_ACTION_SELECTOR);
      if (actionControl && !root.contains(actionControl)) {
        if (actionControl.getBoundingClientRect().height <= maxActionHeight) return false;
      }
    }
  }
  return true;
}

export default function SupportDock() {
  const [open, setOpen] = useState(false);
  const [hasModalOpen, setHasModalOpen] = useState(false);
  const [lift, setLift] = useState(0);
  const [yielded, setYielded] = useState(false);
  const [openBelow, setOpenBelow] = useState(false);
  // An institute can switch its assistant off; then only WhatsApp is offered.
  const [hasAssistant, setHasAssistant] = useState(true);
  const rootRef = useRef(null);
  const launcherRef = useRef(null);
  const wasModalOpenedByDockRef = useRef(false);
  const prevHasModalOpenRef = useRef(false);
  const shouldReduceMotion = useReducedMotion();
  const { pathname } = useLocation();

  const phoneNumber = "919000198239";
  const message = "Hello! I'm interested in your programs.";
  const whatsappUrl = `https://wa.me/${phoneNumber}?text=${encodeURIComponent(message)}`;

  // Hide dock while any blocking modal dialog, the open assistant panel, or the
  // open mobile navigation drawer has priority. Single coalesced observer.
  useEffect(() => {
    let frame = 0;
    const checkModals = () => {
      frame = 0;
      const openDialog = document.querySelector(
        `[role="dialog"][aria-modal="true"],${ASSISTANT_PANEL_SELECTOR}`
      );
      const menuClose = document.querySelector('button[aria-label="Close menu"]');
      const mobileMenuOpen = Boolean(menuClose && menuClose.getClientRects().length > 0);
      setHasModalOpen(Boolean(openDialog) || mobileMenuOpen);
    };
    const schedule = () => {
      if (!frame) frame = window.requestAnimationFrame(checkModals);
    };
    checkModals();
    const observer = new MutationObserver(schedule);
    observer.observe(document.body, { childList: true, subtree: true, attributes: true });
    return () => {
      observer.disconnect();
      if (frame) window.cancelAnimationFrame(frame);
    };
  }, []);

  useEffect(() => {
    if (prevHasModalOpenRef.current && !hasModalOpen && wasModalOpenedByDockRef.current) {
      wasModalOpenedByDockRef.current = false;
      window.requestAnimationFrame(() => {
        launcherRef.current?.focus({ preventScroll: true });
      });
    }
    prevHasModalOpenRef.current = hasModalOpen;
  }, [hasModalOpen]);

  useEffect(() => {
    if (!open) return undefined;
    const onKeyDown = (e) => {
      if (e.key === "Escape") {
        setOpen(false);
        window.requestAnimationFrame(() => {
          launcherRef.current?.focus({ preventScroll: true });
        });
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [open]);

  // 3-tier collision-aware right-edge placement:
  // Tier 1 clears forms + controls <= 150px (FAQ stacks, contact cards, CTAs).
  // Tier 2 clears forms + compact buttons/links <= 80px (falls back onto blank
  // card padding on tall multi-card bands instead of hiding across long scrolls).
  // Tier 3 yields calmly (hidden + tabIndex=-1) when all slots hit compact controls
  // or a focused form input, restoring as soon as scroll/focus clears.
  const evaluateSlot = useCallback(() => {
    const root = rootRef.current;
    if (!root || root.contains(document.activeElement)) return;

    const candidateLifts = getCandidateLifts();
    const activeEl = document.activeElement;
    const activeFormRect =
      activeEl instanceof HTMLElement && activeEl.matches(FORM_SELECTOR)
        ? activeEl.getBoundingClientRect()
        : null;
    const paddedFocusRect = activeFormRect
      ? {
          x: activeFormRect.left - 6,
          y: activeFormRect.top - 6,
          right: activeFormRect.right + 6,
          bottom: activeFormRect.bottom + 6,
        }
      : null;

    const clearsFocused = (candidate) =>
      !paddedFocusRect || !rectsOverlap(getSlotRect(candidate), paddedFocusRect);

    let chosen = candidateLifts.find(
      (candidate) => clearsFocused(candidate) && liftIsFree(candidate, root, 150)
    );
    if (chosen === undefined) {
      chosen = candidateLifts.find(
        (candidate) => clearsFocused(candidate) && liftIsFree(candidate, root, 80)
      );
    }

    if (chosen === undefined) {
      setYielded(true);
      return;
    }

    setYielded(false);
    setOpenBelow(getSlotRect(chosen).y < 210);
    setLift((prev) => (prev === chosen ? prev : chosen));
  }, []);

  useEffect(() => {
    if (open || hasModalOpen) return undefined;
    let timer = 0;
    let lastY = window.scrollY;
    let lastTime = performance.now();

    const schedule = (delay) => {
      window.clearTimeout(timer);
      timer = window.setTimeout(() => {
        timer = 0;
        evaluateSlot();
      }, delay);
    };

    const onScroll = () => {
      const now = performance.now();
      const y = window.scrollY;
      const dy = Math.abs(y - lastY);
      const dt = Math.max(1, now - lastTime);
      lastY = y;
      lastTime = now;
      // Ignore Lenis sub-pixel settle tails once a timer is pending.
      if (dy / dt > 0.08 || !timer) {
        schedule(120);
      }
    };

    const onResize = () => schedule(160);
    const onFocusChange = (event) => {
      const target = event.target;
      schedule(target instanceof HTMLElement && target.matches(FORM_SELECTOR) ? 80 : 120);
    };

    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onResize);
    document.addEventListener("focusin", onFocusChange);
    document.addEventListener("focusout", onFocusChange);
    schedule(300);

    return () => {
      window.clearTimeout(timer);
      window.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onResize);
      document.removeEventListener("focusin", onFocusChange);
      document.removeEventListener("focusout", onFocusChange);
    };
  }, [evaluateSlot, open, hasModalOpen, pathname]);

  // Reset position and menu state when changing routes.
  const [slotPath, setSlotPath] = useState(pathname);
  if (slotPath !== pathname) {
    setSlotPath(pathname);
    setLift(0);
    setYielded(false);
    setOpenBelow(false);
    setOpen(false);
  }

  const handleToggleMenu = () => {
    setHasAssistant(Boolean(document.querySelector(ASSISTANT_LAUNCHER_SELECTOR)));
    setOpen((prev) => {
      const next = !prev;
      if (next) {
        setOpenBelow(getSlotRect(lift).y < 210);
      }
      return next;
    });
  };

  const handleOpenAssistant = () => {
    wasModalOpenedByDockRef.current = true;
    setOpen(false);
    const assistantButton = document.querySelector(ASSISTANT_LAUNCHER_SELECTOR);
    if (assistantButton instanceof HTMLElement) {
      assistantButton.click();
    }
  };

  if (hasModalOpen) return null;

  const isHidden = yielded && !open;

  return (
    <div
      ref={rootRef}
      aria-hidden={isHidden || undefined}
      className={`fixed z-[75] flex items-end gap-2.5 right-[16px] bottom-[calc(16px+var(--dock-lift))] sm:right-[20px] sm:bottom-[calc(18px+var(--dock-lift))] lg:right-[24px] lg:bottom-[calc(24px+var(--dock-lift))] transition-[bottom,opacity] duration-200 ease-[cubic-bezier(0.22,1,0.36,1)] motion-reduce:transition-none ${
        openBelow ? "flex-col-reverse" : "flex-col"
      } ${isHidden ? "pointer-events-none opacity-0" : "opacity-100"}`}
      style={{ "--dock-lift": `${lift}px`, paddingBottom: "env(safe-area-inset-bottom, 0px)" }}
    >
      <AnimatePresence>
        {open && (
          <motion.div
            id="kini-support-menu"
            role="region"
            aria-label="Support options"
            initial={shouldReduceMotion ? false : { opacity: 0, y: openBelow ? -8 : 8, scale: 0.96 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={shouldReduceMotion ? undefined : { opacity: 0, y: openBelow ? -8 : 8, scale: 0.96 }}
            transition={{ duration: 0.2, ease: EASE }}
            className="w-60 max-w-[calc(100vw-2rem)] overflow-hidden rounded-2xl border border-white/10 bg-[#071A2B] p-1.5 text-white shadow-[0_12px_32px_rgba(7,26,43,0.34)]"
          >
            {hasAssistant && <button
              type="button"
              onClick={handleOpenAssistant}
              className="flex min-h-[44px] w-full items-center gap-3 rounded-xl px-2.5 py-2 text-left text-sm font-medium text-white transition-colors hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
            >
              <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-[#F39924] text-[#071A2B]">
                <Sparkles className="h-4 w-4" aria-hidden="true" />
              </span>
              <span className="min-w-0">
                <span className="block font-semibold">Kini Assistant</span>
                <span className="block text-[11px] text-slate-300">Ask about courses &amp; careers</span>
              </span>
            </button>}

            <a
              href={whatsappUrl}
              target="_blank"
              rel="noopener noreferrer"
              onClick={() => setOpen(false)}
              className="mt-1 flex min-h-[44px] w-full items-center gap-3 rounded-xl px-2.5 py-2 text-left text-sm font-medium text-white transition-colors hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
            >
              <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-[#25D366] text-white">
                <FaWhatsapp className="h-4 w-4" aria-hidden="true" />
              </span>
              <span className="min-w-0">
                <span className="block font-semibold">WhatsApp</span>
                <span className="block text-[11px] text-slate-300">Chat with admissions</span>
              </span>
            </a>
          </motion.div>
        )}
      </AnimatePresence>

      <motion.button
        ref={launcherRef}
        type="button"
        tabIndex={isHidden ? -1 : undefined}
        onClick={handleToggleMenu}
        whileHover={shouldReduceMotion ? undefined : { scale: 1.04 }}
        whileTap={shouldReduceMotion ? undefined : { scale: 0.97 }}
        transition={{ duration: 0.18, ease: EASE }}
        aria-expanded={open}
        aria-controls="kini-support-menu"
        aria-label={open ? "Close support options" : "Open support options"}
        className="flex h-[48px] w-[48px] min-h-[48px] min-w-[48px] items-center justify-center rounded-full border border-white/15 bg-[#071A2B] text-white shadow-[0_8px_24px_rgba(7,26,43,0.3)] transition-colors duration-200 hover:bg-[#0F2E49] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] focus-visible:ring-offset-2 focus-visible:ring-offset-[#071A2B]"
      >
        {open ? (
          <X className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
        ) : (
          <MessageCircle className="h-5 w-5 text-[#F39924]" aria-hidden="true" />
        )}
      </motion.button>
    </div>
  );
}
