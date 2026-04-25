"use client";

import { createContext, useContext, useState, useCallback, type ReactNode } from "react";

interface ToastCtx {
  toast: (m: string) => void;
}

const ToastContext = createContext<ToastCtx>({ toast: () => {} });

export function ToastProvider({ children }: { children: ReactNode }) {
  const [msg, setMsg] = useState<string | null>(null);
  const [show, setShow] = useState(false);

  const toast = useCallback((m: string) => {
    setMsg(m);
    setShow(true);
    setTimeout(() => setShow(false), 2200);
  }, []);

  return (
    <ToastContext.Provider value={{ toast }}>
      {children}
      <div
        className={`fixed bottom-6 right-6 bg-[#111] border border-white/10 text-white px-4 py-2.5 rounded-xl shadow-2xl text-sm font-medium transition-all duration-300 z-50 ${
          show ? "translate-y-0 opacity-100" : "translate-y-20 opacity-0"
        }`}
      >
        {msg}
      </div>
    </ToastContext.Provider>
  );
}

export const useToast = () => useContext(ToastContext);
