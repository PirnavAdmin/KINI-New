import { useLayoutEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { ArrowLeft, Moon, Sun, X } from "lucide-react";
import { useThemeContext } from "@shared/context/ThemeContext";
import AuthHero from "../components/AuthHero";
import { StudentRegistrationForm } from "../components/RegistrationForm";

export default function Register() {
  const { isDark, toggle: toggleTheme } = useThemeContext();
  const navigate = useNavigate();
  const [selectedRole, setSelectedRole] = useState("Student");
  const handleClose = () => navigate("/");

  useLayoutEffect(() => {
    const prevMinWidth = document.body.style.minWidth;
    document.body.style.minWidth = "0";
    return () => {
      document.body.style.minWidth = prevMinWidth;
    };
  }, []);

  return (
    <div
      className={`flex min-h-dvh w-full max-w-full items-center justify-center overflow-x-clip px-3 py-5 transition-colors sm:px-6 lg:px-8 ${
        isDark ? "bg-[#071A2B] text-white" : "bg-[#FAF9F6] text-[#0F172A]"
      }`}
    >
      <div
        className={`relative grid w-full min-w-0 max-w-6xl grid-cols-1 overflow-hidden rounded-2xl border shadow-xl lg:grid-cols-[41%_59%] ${
          isDark ? "border-white/10 bg-[#0F2E49]" : "border-[#E2E8F0] bg-white"
        }`}
      >
        {/* Compact mobile brand header (<header> landmark, >=44px controls) */}
        <header className="flex items-center justify-between gap-2 bg-[#071A2B] px-4 py-3 lg:hidden">
          <Link
            to="/"
            aria-label="Kini Edx Hub home"
            className="inline-flex min-h-[44px] items-center rounded-xl bg-white px-2.5 py-1 shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
          >
            <img
              src="/kini-logo.png"
              alt="Kini Edx Hub"
              className="h-7 w-auto object-contain"
            />
          </Link>

          <div className="flex items-center gap-1.5">
            <Link
              to="/"
              className="inline-flex min-h-[44px] items-center gap-1 rounded-xl border border-white/15 bg-white/5 px-3 text-xs font-semibold text-white transition hover:bg-white/15 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
            >
              <ArrowLeft size={14} aria-hidden="true" />
              <span>Website</span>
            </Link>
            <button
              type="button"
              onClick={toggleTheme}
              aria-label={isDark ? "Switch to light theme" : "Switch to dark theme"}
              className="flex h-[44px] w-[44px] items-center justify-center rounded-xl border border-white/15 bg-white/5 text-white transition hover:bg-white/15 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
            >
              {isDark ? <Sun size={18} className="text-[#F39924]" /> : <Moon size={18} />}
            </button>
            <button
              type="button"
              onClick={handleClose}
              aria-label="Close registration"
              className="flex h-[44px] w-[44px] items-center justify-center rounded-xl border border-white/15 bg-white/5 text-white transition hover:bg-white/15 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924]"
            >
              <X size={18} />
            </button>
          </div>
        </header>

        {/* Desktop brand panel */}
        <div className="hidden lg:block">
          <AuthHero variant="editorial" mode="register" activeRole={selectedRole} />
        </div>

        {/* Form workspace (<main> landmark) */}
        <main
          id="main-content"
          className="relative flex min-w-0 flex-col justify-center px-4 py-6 sm:px-8 sm:py-8 lg:px-10 lg:py-8"
        >
          <div className="mb-4 hidden items-center justify-between gap-2 lg:flex">
            <Link
              to="/"
              className={`inline-flex min-h-[44px] items-center gap-1.5 rounded-xl px-2 text-xs font-semibold transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                isDark ? "text-slate-300 hover:text-white" : "text-[#475569] hover:text-[#0F172A]"
              }`}
            >
              <ArrowLeft size={15} aria-hidden="true" />
              <span>Back to Website</span>
            </Link>

            <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={toggleTheme}
                aria-label={isDark ? "Switch to light theme" : "Switch to dark theme"}
                className={`flex h-[44px] w-[44px] items-center justify-center rounded-xl border transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                  isDark
                    ? "border-white/15 bg-[#071A2B] text-[#F39924] hover:bg-white/10"
                    : "border-[#E2E8F0] bg-[#FAF9F6] text-[#0F172A] hover:bg-slate-100"
                }`}
              >
                {isDark ? <Sun size={18} /> : <Moon size={18} />}
              </button>
              <button
                type="button"
                onClick={handleClose}
                aria-label="Close registration"
                className={`flex h-[44px] w-[44px] items-center justify-center rounded-xl border transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F39924] ${
                  isDark
                    ? "border-white/15 bg-[#071A2B] text-slate-300 hover:bg-white/10 hover:text-white"
                    : "border-[#E2E8F0] bg-[#FAF9F6] text-[#475569] hover:bg-slate-100 hover:text-[#0F172A]"
                }`}
              >
                <X size={18} />
              </button>
            </div>
          </div>

          <StudentRegistrationForm
            isDark={isDark}
            onBack={handleClose}
            onRoleChange={setSelectedRole}
          />
        </main>
      </div>
    </div>
  );
}
