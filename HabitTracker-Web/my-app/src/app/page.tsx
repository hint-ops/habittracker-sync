"use client";

import { useState, useEffect, useCallback } from "react";
import {
  store,
  toggleHabit,
  calcStreak,
  weekRate,
  todayStr,
  isSch,
  seed,
  autoSync,
} from "@/lib/store";
import { useToast } from "@/components/Toast";
import Heatmap from "@/components/Heatmap";
import Sidebar from "@/components/Sidebar";
import {
  CheckCircle,
  Flame,
  CalendarCheck,
  Trophy,
  Zap,
} from "lucide-react";

function Header() {
  const p = store.profile();
  const lv = Math.floor((p.xp || 0) / 100) + 1;
  return (
    <header className="h-14 border-b border-white/5 flex items-center justify-between px-6 shrink-0">
      <h1 className="text-lg font-bold text-white">ホーム</h1>
      <div className="flex items-center gap-3">
        <div className="flex items-center gap-2 bg-[#111] px-3 py-1 rounded-full border border-white/5 text-xs">
          <Zap className="w-3 h-3 text-yellow-400" />
          <span className="font-semibold text-white">Lv.{lv}</span>
          <span className="text-gray-500">{p.xp || 0}XP</span>
        </div>
        <div className="w-7 h-7 rounded-full bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] flex items-center justify-center text-sm">
          {p.e}
        </div>
      </div>
    </header>
  );
}

export default function DashboardPage() {
  const [, forceUpdate] = useState(0);
  const rerender = useCallback(() => forceUpdate((c) => c + 1), []);
  const { toast } = useToast();

  useEffect(() => {
    seed();
    rerender();
    const t = setInterval(() => {
      autoSync();
      rerender();
    }, 30000);
    return () => clearInterval(t);
  }, [rerender]);

  const h = store.habits();
  const r = store.records();
  const t = store.todos();
  const p = store.profile();
  const doneToday = r.filter((x) => x.d === todayStr()).length;
  const totalToday = h.filter((x) => isSch(x, todayStr())).length;
  const maxSt = Math.max(0, ...h.map((x) => calcStreak(x.id, r)));
  const wr = weekRate();

  const statCards = [
    {
      label: "今日の達成",
      value: `${doneToday}/${totalToday}`,
      icon: CheckCircle,
      color: "text-emerald-400",
      bg: "bg-emerald-500/15",
    },
    {
      label: "連続日数",
      value: `${maxSt}日`,
      icon: Flame,
      color: "text-orange-400",
      bg: "bg-orange-500/15",
    },
    {
      label: "週間達成率",
      value: `${wr}%`,
      icon: CalendarCheck,
      color: "text-sky-400",
      bg: "bg-sky-500/15",
    },
    {
      label: "レベル",
      value: `${Math.floor((p.xp || 0) / 100) + 1}`,
      icon: Trophy,
      color: "text-purple-400",
      bg: "bg-purple-500/15",
    },
  ];

  return (
    <div className="flex h-screen w-full overflow-hidden">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden bg-[#0a0a0a]">
        <Header />
        <main className="flex-1 overflow-y-auto">
          <div className="p-6 space-y-5 max-w-6xl mx-auto animate-[si_.3s_ease]">
            {/* Stats */}
            <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
              {statCards.map((s) => (
                <div
                  key={s.label}
                  className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-4 hover:-translate-y-0.5 hover:shadow-[0_8px_30px_rgba(69,183,209,0.15)] transition-all"
                >
                  <div className="flex items-center gap-2 mb-1">
                    <div className={`w-7 h-7 rounded-md ${s.bg} flex items-center justify-center`}>
                      <s.icon className={`w-3.5 h-3.5 ${s.color}`} />
                    </div>
                    <span className="text-xs text-gray-400">{s.label}</span>
                  </div>
                  <div className="text-xl font-bold text-white">{s.value}</div>
                </div>
              ))}
            </div>

            {/* Today's habits */}
            <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5">
              <h2 className="text-base font-bold text-white mb-3 flex items-center gap-2">
                <CalendarCheck className="w-4 h-4 text-[#45B7D1]" />
                本日の習慣
              </h2>
              <div className="space-y-1.5">
                {h.length ? (
                  h.map((x) => {
                    const done = r.some(
                      (y) => y.h === x.id && y.d === todayStr()
                    );
                    return (
                      <div
                        key={x.id}
                        className={`flex items-center gap-2.5 p-2.5 rounded-lg border border-white/5 ${
                          done ? "bg-white/5" : "bg-[#111]"
                        }`}
                      >
                        <label className="relative cursor-pointer">
                          <input
                            type="checkbox"
                            className="sr-only"
                            checked={done}
                            onChange={() => {
                              toggleHabit(x.id);
                              toast(done ? "記録を削除しました" : "+XP!");
                              rerender();
                            }}
                          />
                          <div
                            className={`w-5 h-5 rounded-md border-2 border-white/20 flex items-center justify-center transition ${
                              done
                                ? "bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] border-transparent"
                                : ""
                            }`}
                          >
                            {done && (
                              <svg
                                className="w-3.5 h-3.5 text-white"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                strokeWidth="3"
                                strokeLinecap="round"
                                strokeLinejoin="round"
                              >
                                <polyline points="20 6 9 17 4 12" />
                              </svg>
                            )}
                          </div>
                        </label>
                        <div className="text-xl">{x.e}</div>
                        <span className="text-sm text-white font-medium flex-1">
                          {x.n}
                        </span>
                        <span className="text-xs text-gray-500">
                          {calcStreak(x.id, r)}日連続
                        </span>
                      </div>
                    );
                  })
                ) : (
                  <div className="text-gray-500 text-sm text-center py-8">
                    習慣がまだありません
                  </div>
                )}
              </div>
            </div>

            {/* Heatmap + Recent todos */}
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
              <div className="lg:col-span-2 space-y-5">
                <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5">
                  <h2 className="text-base font-bold text-white mb-3 flex items-center gap-2">
                    <Flame className="w-4 h-4 text-[#45B7D1]" />
                    活動ヒートマップ
                  </h2>
                  <Heatmap />
                </div>
              </div>
              <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5">
                <h2 className="text-base font-bold text-white mb-3 flex items-center gap-2">
                  <CheckCircle className="w-4 h-4 text-[#45B7D1]" />
                  最近のTODO
                </h2>
                <div className="space-y-2">
                  {t.slice(0, 5).map((x) => (
                    <div
                      key={x.id}
                      className="flex items-center gap-2 text-sm text-gray-300"
                    >
                      <div
                        className={`w-2 h-2 rounded-full ${
                          x.dn ? "bg-emerald-400" : "bg-gray-600"
                        }`}
                      />
                      <span className={x.dn ? "line-through text-gray-500" : ""}>
                        {x.t}
                      </span>
                    </div>
                  ))}
                  {!t.length && (
                    <div className="text-gray-500 text-sm text-center py-4">
                      TODOがありません
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}
