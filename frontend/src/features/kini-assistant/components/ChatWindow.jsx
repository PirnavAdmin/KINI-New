import { useEffect, useMemo, useRef, useState } from "react";
import { createPortal } from "react-dom";
import { useLocation } from "react-router-dom";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { ChevronDown, Sparkles } from "lucide-react";
import { useAssistantContext } from "../contexts/AssistantContext";
import AssistantHeader from "./AssistantHeader";
import ChatInput from "./ChatInput";
import ChatMessage from "./ChatMessage";
import ConversationSidebar from "./ConversationSidebar";
import QuickActions from "./QuickActions";
import WelcomeState from "@shared/components/kini-assistant/WelcomeState";
import "./public-assistant.css";

const EASE = [0.22, 1, 0.36, 1];

// Public landing routes (LandingLayout) plus Enrollment get the compact D3 public
// presentation. Unrelated guest-facing routes and authenticated portal routes
// preserve the default workspace UI. Presentation only: session identity,
// storage and AssistantSession keys are untouched.
const PUBLIC_PRESENTATION_PATHS = new Set([
  "/", "/about", "/contact", "/faq", "/mission-vision", "/who-we-are", "/organization-structure",
  "/team-gallery", "/why-choose-us", "/why-choose-us-about", "/founder-section", "/student-reviews",
  "/success-stories", "/lightfall", "/programs", "/project-new", "/corporate-training", "/internships",
  "/placement", "/placements", "/students", "/premium-dashboard", "/terms-conditions", "/privacy-policy",
  "/enrollment",
]);

export default function ChatWindow() {
  const { pathname } = useLocation();
  const reduceMotion = useReducedMotion();
  const {
    isAuthenticated,
    messages,
    input,
    setInput,
    isSending,
    lastContext,
    selectedCourse,
    selectedMentor,
    learningGoal,
    careerGoal,
    language,
    clearChat,
    sendMessage,
    retryMessage,
    markFeedback,
    quickPrompts,
    suggestedActions,
  } = useAssistantContext();

  const normalizedPath = pathname.length > 1 ? pathname.replace(/\/+$/, "") : pathname;
  const compact = PUBLIC_PRESENTATION_PATHS.has(normalizedPath);
  const variant = compact ? "public" : "default";

  const [open, setOpen] = useState(false);
  const [insightsOpen, setInsightsOpen] = useState(true);
  const showInsights = isAuthenticated && insightsOpen && !compact;
  const [showJumpToBottom, setShowJumpToBottom] = useState(false);
  const [hasOpenDialog, setHasOpenDialog] = useState(false);
  const scrollRef = useRef(null);
  const textareaRef = useRef(null);
  const launcherRef = useRef(null);
  const wasOpenRef = useRef(false);

  const messageCountLabel = `${messages.length} message${messages.length === 1 ? "" : "s"}`;
  const welcomeSuggestions = useMemo(
    () => suggestedActions.slice(0, 4),
    [suggestedActions],
  );
  const sidebarContext = useMemo(
    () => ({
      ...lastContext,
      selectedCourse,
      selectedMentor,
      learningGoal,
      careerGoal,
      language,
    }),
    [
      careerGoal,
      language,
      learningGoal,
      lastContext,
      selectedCourse,
      selectedMentor,
    ],
  );

  useEffect(() => {
    if (!open) return;
    textareaRef.current?.focus({ preventScroll: true });
  }, [open]);

  // Restore focus to the visible launcher that opened the panel. Launchers that
  // are hidden (landing pages use SupportDock) are skipped, and focus never
  // overrides an active modal.
  useEffect(() => {
    if (wasOpenRef.current && !open) {
      const frame = window.requestAnimationFrame(() => {
        const launcher = launcherRef.current;
        if (!launcher || launcher.getClientRects().length === 0) return;
        if (document.querySelector('[role="dialog"][aria-modal="true"]')) return;
        launcher.focus({ preventScroll: true });
      });
      wasOpenRef.current = open;
      return () => window.cancelAnimationFrame(frame);
    }
    wasOpenRef.current = open;
    return undefined;
  }, [open]);

  useEffect(() => {
    if (!textareaRef.current) return;
    textareaRef.current.style.height = "auto";
    textareaRef.current.style.height = `${Math.min(textareaRef.current.scrollHeight, 132)}px`;
  }, [input]);

  useEffect(() => {
    const handleEscape = (event) => {
      if (event.key === "Escape") setOpen(false);
    };

    window.addEventListener("keydown", handleEscape);
    return () => window.removeEventListener("keydown", handleEscape);
  }, []);

  useEffect(() => {
    if (typeof document === "undefined") return undefined;

    const update = () => {
      setHasOpenDialog(
        Boolean(document.querySelector('[role="dialog"][aria-modal="true"]')),
      );
    };

    update();

    const observer = new MutationObserver(update);
    observer.observe(document.body, {
      subtree: true,
      childList: true,
      attributes: true,
      attributeFilter: ["role", "aria-modal", "class", "style"],
    });

    window.addEventListener("resize", update);

    return () => {
      observer.disconnect();
      window.removeEventListener("resize", update);
    };
  }, []);

  useEffect(() => {
    const el = scrollRef.current;
    if (!el) return;
    el.scrollTo({ top: el.scrollHeight, behavior: "smooth" });
    setShowJumpToBottom(false);
  }, [messages, open, isSending]);

  const scrollToBottom = () => {
    scrollRef.current?.scrollTo({
      top: scrollRef.current.scrollHeight,
      behavior: "smooth",
    });
    setShowJumpToBottom(false);
  };

  const onSend = () => sendMessage();
  const portalTarget = typeof document !== "undefined" ? document.body : null;
  const portalContent = (
    <>
      {!open && !hasOpenDialog ? (
        <motion.button
          ref={launcherRef}
          type="button"
          data-public-assistant={compact ? "launcher" : undefined}
          onClick={() => setOpen((value) => !value)}
          aria-label="Open Kini Assistant"
          aria-expanded={open}
          aria-controls="kini-assistant-panel"
          whileHover={reduceMotion ? undefined : { scale: 1.04 }}
          whileTap={reduceMotion ? undefined : { scale: 0.97 }}
          className={
            compact
              ? "fixed bottom-20 right-4 z-[80] grid h-[48px] w-[48px] min-h-[48px] min-w-[48px] place-items-center rounded-full border border-white/15 bg-[#071A2B] text-[#F39924] shadow-[0_8px_24px_rgba(7,26,43,0.3)] transition-colors duration-200 hover:bg-[#0F2E49] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] focus-visible:ring-offset-2 focus-visible:ring-offset-[#071A2B] sm:bottom-6 sm:right-6"
              : "fixed bottom-20 right-4 z-[80] grid h-12 w-12 place-items-center rounded-2xl bg-gradient-to-br from-[#143A5B] via-[#174D72] to-[#FF981B] text-white shadow-[0_14px_36px_rgba(8,95,167,0.24)] ring-1 ring-white/50 backdrop-blur sm:bottom-6 sm:right-6"
          }
        >
          {compact ? (
            <Sparkles className="h-5 w-5" aria-hidden="true" />
          ) : (
            <span className="grid h-9 w-9 place-items-center rounded-xl bg-white/14">
              <Sparkles className="h-5 w-5" />
            </span>
          )}
        </motion.button>
      ) : null}

      <AnimatePresence>
        {open && (
          <motion.section
            id="kini-assistant-panel"
            role="dialog"
            aria-label="Kini Assistant"
            initial={compact ? (reduceMotion ? false : { opacity: 0, y: 12, scale: 0.98 }) : { opacity: 0, y: 18, scale: 0.98 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={compact ? (reduceMotion ? undefined : { opacity: 0, y: 12, scale: 0.98 }) : { opacity: 0, y: 18, scale: 0.98 }}
            transition={compact ? { duration: 0.2, ease: EASE } : { duration: 0.22, ease: [0.16, 1, 0.3, 1] }}
            className={
              compact
                ? "fixed inset-x-0 bottom-0 z-[90] h-[88dvh] w-full overflow-hidden rounded-t-2xl border border-[#E2E8F0] bg-white shadow-[0_-12px_40px_rgba(7,26,43,0.22)] dark:border-white/10 dark:bg-[#0B2237] sm:inset-auto sm:bottom-6 sm:right-6 sm:h-[min(620px,calc(100dvh-3rem))] sm:w-[min(420px,calc(100vw-2rem))] sm:rounded-2xl sm:shadow-[0_18px_48px_rgba(7,26,43,0.28)]"
                : "fixed inset-x-0 bottom-0 z-[90] h-[92dvh] w-full overflow-hidden rounded-t-[2rem] border border-slate-200 bg-white/92 shadow-[0_-24px_80px_rgba(15,23,42,0.22)] backdrop-blur-2xl dark:border-slate-800 dark:bg-slate-950/92 sm:inset-auto sm:bottom-[5.75rem] sm:right-6 sm:h-[min(82dvh,46rem)] sm:w-[min(72rem,calc(100vw-1.5rem))] sm:rounded-[1.8rem]"
            }
          >
            {compact ? null : (
              <div className="absolute inset-0 bg-[radial-gradient(circle_at_top_left,rgba(8,95,167,0.12),transparent_30%),radial-gradient(circle_at_top_right,rgba(92,163,71,0.12),transparent_25%)]" />
            )}

            <div className="relative flex h-full min-h-0 flex-col">
              <AssistantHeader
                variant={variant}
                messageCountLabel={messageCountLabel}
                allowInsights={isAuthenticated}
                insightsOpen={insightsOpen}
                onToggleInsights={() => setInsightsOpen((value) => !value)}
                onClearChat={clearChat}
                onClose={() => setOpen(false)}
              />

              <div
                className={`relative grid min-h-0 flex-1 ${compact ? "grid-cols-1 grid-rows-[minmax(0,1fr)]" : showInsights ? "xl:grid-cols-[minmax(0,1fr)_19rem]" : "lg:grid-cols-1"}`}
              >
                <div className="flex min-h-0 min-w-0 flex-col">
                  <div
                    ref={scrollRef}
                    onScroll={(event) => {
                      const { scrollTop, scrollHeight, clientHeight } =
                        event.currentTarget;
                      setShowJumpToBottom(
                        scrollHeight - scrollTop - clientHeight > 120,
                      );
                    }}
                    {...(compact ? { role: "log", "aria-live": "polite", "aria-relevant": "additions", "aria-label": "Conversation" } : {})}
                    className={`relative min-h-0 flex-1 overflow-y-auto scroll-smooth ${compact ? "bg-[#FAF9F6] px-3 py-3 dark:bg-[#071A2B] sm:px-4" : "px-3 py-4 sm:px-5 sm:py-5"}`}
                  >
                    <div className="mx-auto flex w-full min-w-0 max-w-4xl flex-col gap-4">
                      {!messages.length ? (
                        <WelcomeState
                          variant={variant}
                          title="Hi, I'm Kini Assistant"
                          subtitle="I can answer questions about your learning, courses, assessments, mentors, placements, and more."
                          suggestions={welcomeSuggestions}
                          onPick={sendMessage}
                        />
                      ) : (
                        <>
                          <QuickActions
                            variant={variant}
                            items={quickPrompts
                              .slice(0, 4)
                              .map((prompt) => ({ label: prompt, prompt }))}
                            onPick={sendMessage}
                          />
                          <div className="space-y-4">
                            {messages.map((message) => (
                              <ChatMessage
                                key={message.id}
                                variant={variant}
                                message={message}
                                onRegenerate={retryMessage}
                                onFeedback={markFeedback}
                                onSpeak={(currentMessage) => {
                                  if (
                                    !window.speechSynthesis ||
                                    typeof window.SpeechSynthesisUtterance ===
                                      "undefined" ||
                                    !currentMessage?.content
                                  )
                                    return;
                                  const utterance =
                                    new window.SpeechSynthesisUtterance(
                                      currentMessage.content.replace(
                                        /[#*_>`]/g,
                                        "",
                                      ),
                                    );
                                  utterance.rate = 1;
                                  utterance.pitch = 1;
                                  window.speechSynthesis.cancel();
                                  window.speechSynthesis.speak(utterance);
                                }}
                              />
                            ))}
                          </div>
                        </>
                      )}
                    </div>

                    <AnimatePresence>
                      {showJumpToBottom ? (
                        <motion.button
                          type="button"
                          onClick={scrollToBottom}
                          initial={{ opacity: 0, y: 8 }}
                          animate={{ opacity: 1, y: 0 }}
                          exit={{ opacity: 0, y: 8 }}
                          className={`absolute bottom-4 right-4 inline-flex items-center gap-2 rounded-full border border-slate-200 bg-white px-3.5 py-2 text-xs font-semibold text-slate-700 shadow-lg shadow-slate-900/10 transition hover:border-[#085FA7]/20 hover:text-[#085FA7] dark:border-slate-800 dark:bg-slate-950 dark:text-slate-200 ${compact ? "min-h-[44px] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]" : ""}`}
                        >
                          <ChevronDown className="h-3.5 w-3.5" />
                          Latest
                        </motion.button>
                      ) : null}
                    </AnimatePresence>
                  </div>

                  <ChatInput
                    variant={variant}
                    isPublic={!isAuthenticated}
                    input={input}
                    onInputChange={setInput}
                    onSubmit={onSend}
                    onKeyDown={(event) => {
                      if (event.key === "Enter" && !event.shiftKey) {
                        event.preventDefault();
                        onSend();
                      }
                    }}
                    isSending={isSending}
                    textareaRef={textareaRef}
                  />
                </div>

                <AnimatePresence initial={false}>
                  {showInsights ? (
                    <motion.aside
                      initial={{ opacity: 0, x: 12 }}
                      animate={{ opacity: 1, x: 0 }}
                      exit={{ opacity: 0, x: 12 }}
                      transition={{ duration: 0.18 }}
                      className="hidden min-h-0 border-l border-slate-200/80 bg-slate-50/70 backdrop-blur xl:block dark:border-slate-800/80 dark:bg-slate-950/70"
                    >
                      <ConversationSidebar context={sidebarContext} />
                    </motion.aside>
                  ) : null}
                </AnimatePresence>
              </div>
            </div>
          </motion.section>
        )}
      </AnimatePresence>
    </>
  );

  return portalTarget ? createPortal(portalContent, portalTarget) : null;
}
