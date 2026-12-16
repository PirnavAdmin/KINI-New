/* eslint-disable react-refresh/only-export-components */
import { Suspense, createContext, lazy, useCallback, useContext, useMemo, useState } from "react";

const RegisterModal = lazy(() => import("@landing-shared/components/RegisterModal"));
const SuccessModal = lazy(() => import("@landing-shared/components/SuccessModal"));

const ModalContext = createContext(null);

// closed -> register -> success -> closed
// One shared "Apply for a Program" modal (RegisterModal) for every public page:
//  - openApplication(): the header's Register button and the Programs page's "Apply for New Batch" buttons.
//    The modal shows its own success message and closes itself, as on the Programs page.
//  - openEnrollment(course): course cards; after sending, the separate SuccessModal follows.
export function ModalProvider({ children }) {
  const [stage, setStage] = useState("closed");
  const [mode, setMode] = useState("enrollment");
  const [selectedCourse, setSelectedCourse] = useState(null);
  // Only start loading the modal chunks the first time they're actually
  // needed, same gating pattern used elsewhere (e.g. Navbar's
  // hasOpenedRegister) — keeps them out of the initial bundle entirely.
  const [hasOpened, setHasOpened] = useState(false);

  const openEnrollment = useCallback((course) => {
    setHasOpened(true);
    setMode("enrollment");
    setSelectedCourse(course ?? null);
    setStage("register");
  }, []);

  const openApplication = useCallback((course) => {
    setHasOpened(true);
    setMode("application");
    setSelectedCourse(course ?? null);
    setStage("register");
  }, []);

  const closeRegister = useCallback(() => {
    setStage("closed");
  }, []);

  const advanceToSuccess = useCallback(() => {
    setStage("success");
  }, []);

  const closeSuccess = useCallback(() => {
    setStage("closed");
    setSelectedCourse(null);
  }, []);

  const value = useMemo(() => ({ openEnrollment, openApplication }), [openEnrollment, openApplication]);

  return (
    <ModalContext.Provider value={value}>
      {children}
      {hasOpened && (
        <Suspense fallback={null}>
          <RegisterModal
            isOpen={stage === "register"}
            onClose={closeRegister}
            course={selectedCourse}
            onSuccess={mode === "enrollment" ? advanceToSuccess : undefined}
          />
          <SuccessModal isOpen={stage === "success"} onClose={closeSuccess} course={selectedCourse} />
        </Suspense>
      )}
    </ModalContext.Provider>
  );
}

/** The shared modal controls, or null outside the public pages' ModalProvider. */
export function useOptionalEnrollment() {
  return useContext(ModalContext);
}

export function useEnrollment() {
  const value = useContext(ModalContext);

  if (!value) {
    throw new Error("useEnrollment must be used within ModalProvider");
  }

  return value;
}
