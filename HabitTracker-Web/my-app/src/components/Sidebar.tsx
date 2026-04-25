"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  LayoutDashboard,
  CheckCircle2,
  ListTodo,
  BookOpen,
  User,
  Settings,
  Trash2,
} from "lucide-react";

const nav = [
  { href: "/", icon: LayoutDashboard, label: "ホーム" },
  { href: "/habits", icon: CheckCircle2, label: "習慣" },
  { href: "/todos", icon: ListTodo, label: "TODO" },
  { href: "/diary", icon: BookOpen, label: "日記" },
  { href: "/profile", icon: User, label: "プロフィール" },
];

export default function Sidebar() {
  const pathname = usePathname();

  return (
    <aside className="w-56 bg-[#111] border-r border-white/5 flex flex-col h-full shrink-0">
      <div className="p-5 flex items-center gap-3">
        <div className="w-9 h-9 rounded-lg bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] flex items-center justify-center text-white font-bold">
          H
        </div>
        <div>
          <div className="font-bold text-white">HabitTracker</div>
          <div className="text-[10px] text-gray-500">Web</div>
        </div>
      </div>
      <nav className="flex-1 px-2 space-y-0.5">
        {nav.map(({ href, icon: Icon, label }) => {
          const active = pathname === href;
          return (
            <Link
              key={href}
              href={href}
              className={`w-full flex items-center gap-3 px-3 py-2 rounded-lg text-sm font-medium text-gray-300 transition ${
                active
                  ? "bg-[#45B7D1]/12 text-[#45B7D1] border-r-[3px] border-[#45B7D1]"
                  : "hover:bg-white/5"
              }`}
            >
              <Icon className="w-4 h-4" />
              {label}
            </Link>
          );
        })}
      </nav>
      <div className="p-3 border-t border-white/5">
        <button
          onClick={() => {
            if (confirm("すべて削除しますか？")) {
              [
                "hw_h",
                "hw_r",
                "hw_t",
                "hw_p",
                "hw_d",
                "hw_rs",
                "hw_rp",
                "hw_pp",
                "hw_ppcs",
                "hw_pex",
                "hw_pst",
                "hw_plg",
                "hw_mp",
                "hw_mv",
                "hw_ml",
                "hw_bl",
                "hw_lc",
                "hw_le",
                "hw_sze",
                "hw_szn",
                "hw_wr",
                "hw_dr",
                "hw_st",
              ].forEach((k) => localStorage.removeItem(k));
              location.reload();
            }
          }}
          className="w-full flex items-center gap-2 px-3 py-2 rounded-lg text-sm text-red-400 hover:bg-red-500/10 transition"
        >
          <Trash2 className="w-4 h-4" />
          リセット
        </button>
      </div>
    </aside>
  );
}
