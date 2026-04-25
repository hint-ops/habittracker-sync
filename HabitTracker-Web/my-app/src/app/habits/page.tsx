"use client";

import { useState, useCallback } from "react";
import {
  store,
  toggleHabit,
  calcStreak,
  todayStr,
  isSch,
  addHabit,
} from "@/lib/store";
import { useToast } from "@/components/Toast";
import Sidebar from "@/components/Sidebar";
import Heatmap from "@/components/Heatmap";
import { Plus, X, Check, Flame } from "lucide-react";

export default function HabitsPage() {
  const [, forceUpdate] = useState(0);
  const rerender = useCallback(() => forceUpdate((c) => c + 1), []);
  const { toast } = useToast();
  const [showAdd, setShowAdd] = useState(false);
  const [newName, setNewName] = useState("");
  const [newEmoji, setNewEmoji] = useState("📝");
  const [newCat, setNewCat] = useState("Other");
  const [selectedHabit, setSelectedHabit] = useState<string | null>(null);

  const h = store.habits();
  const r = store.records();

  return (
    <div className="flex h-screen w-full overflow-hidden">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden bg-[#0a0a0a]">
        <header className="h-14 border-b border-white/5 flex items-center justify-between px-6 shrink-0">
          <h1 className="text-lg font-bold text-white">習慣</h1>
          <button
            onClick={() => setShowAdd(true)}
            className="px-4 py-2 rounded-xl bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] text-white text-sm font-medium hover:opacity-90 flex items-center gap-2"
          >
            <Plus className="w-4 h-4" /> 新規
          </button>
        </header>
        <main className="flex-1 overflow-y-auto p-6">
          <div className="max-w-5xl mx-auto space-y-6">
            {selectedHabit ? (
              <HabitDetail
                hid={selectedHabit}
                onBack={() => setSelectedHabit(null)}
              />
            ) : (
              <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5">
                <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
                  {h.map((x) => {
                    const st = calcStreak(x.id, r);
                    const done = r.some(
                      (y) => y.h === x.id && y.d === todayStr()
                    );
                    return (
                      <div
                        key={x.id}
                        onClick={() => setSelectedHabit(x.id)}
                        className="flex items-center gap-3 p-3 rounded-lg bg-[#111] border border-white/5 hover:border-[#45B7D1]/30 cursor-pointer transition hover:-translate-y-0.5 hover:shadow-[0_8px_30px_rgba(69,183,209,0.15)]"
                      >
                        <div className="w-9 h-9 rounded-lg bg-white/5 flex items-center justify-center text-xl">
                          {x.e || "📝"}
                        </div>
                        <div className="flex-1 min-w-0">
                          <div className="text-sm font-medium text-white truncate">
                            {x.n}
                          </div>
                          <div className="text-xs text-gray-500">
                            Streak {st}日
                          </div>
                        </div>
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            toggleHabit(x.id);
                            toast(done ? "記録を削除しました" : "+XP!");
                            rerender();
                          }}
                          className={`w-8 h-8 rounded-lg flex items-center justify-center transition ${
                            done
                              ? "bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] text-white"
                              : "border border-white/20 text-gray-500 hover:border-[#45B7D1]"
                          }`}
                        >
                          <Check className="w-4 h-4" />
                        </button>
                      </div>
                    );
                  })}
                  {!h.length && (
                    <div className="text-gray-500 text-sm text-center py-8 col-span-2">
                      習慣がありません
                    </div>
                  )}
                </div>
              </div>
            )}
          </div>
        </main>
      </div>

      {showAdd && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60">
          <div className="bg-[#111] border border-white/10 rounded-2xl p-6 w-full max-w-md space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-bold text-white">新しい習慣</h3>
              <button
                onClick={() => setShowAdd(false)}
                className="text-gray-400 hover:text-white"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
            <input
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              placeholder="習慣名"
              value={newName}
              onChange={(e) => setNewName(e.target.value)}
            />
            <input
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              placeholder="絵文字"
              value={newEmoji}
              onChange={(e) => setNewEmoji(e.target.value)}
            />
            <select
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              value={newCat}
              onChange={(e) => setNewCat(e.target.value)}
            >
              <option>Health</option>
              <option>Study</option>
              <option>Other</option>
            </select>
            <button
              onClick={() => {
                if (!newName.trim()) return;
                addHabit(newName, newEmoji, newCat, [1, 2, 3, 4, 5]);
                toast("習慣を追加しました");
                setShowAdd(false);
                setNewName("");
                rerender();
              }}
              className="w-full py-2 rounded-xl bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] text-white text-sm font-medium hover:opacity-90"
            >
              追加
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

function HabitDetail({ hid, onBack }: { hid: string; onBack: () => void }) {
  const h = store.habits().find((x) => x.id === hid);
  if (!h) return null;
  const st = calcStreak(h.id, store.records());
  return (
    <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5 space-y-4">
      <button
        onClick={onBack}
        className="text-sm text-gray-400 hover:text-white"
      >
        ← 戻る
      </button>
      <div className="flex items-center gap-3">
        <div className="text-3xl">{h.e}</div>
        <div>
          <div className="text-lg font-bold text-white">{h.n}</div>
          <div className="text-xs text-gray-500 flex items-center gap-1">
            <Flame className="w-3 h-3 text-orange-400" />
            {st}日連続
          </div>
        </div>
      </div>
      <div>
        <h4 className="text-sm font-semibold text-gray-300 mb-2">
          活動ヒートマップ
        </h4>
        <Heatmap hid={hid} />
      </div>
    </div>
  );
}
