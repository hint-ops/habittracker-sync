"use client";

import { useState, useCallback } from "react";
import { store, addDiary, dk } from "@/lib/store";
import { useToast } from "@/components/Toast";
import Sidebar from "@/components/Sidebar";
import { Plus, X } from "lucide-react";

const moodEmoji: Record<string, string> = {
  amazing: "🤩",
  good: "😊",
  neutral: "😐",
  bad: "😔",
  terrible: "😢",
};

export default function DiaryPage() {
  const [, forceUpdate] = useState(0);
  const rerender = useCallback(() => forceUpdate((c) => c + 1), []);
  const { toast } = useToast();
  const [showAdd, setShowAdd] = useState(false);
  const [newBody, setNewBody] = useState("");
  const [newMood, setNewMood] = useState("good");
  const [newTags, setNewTags] = useState("");

  const d = store.diary().sort((a, b) => b.d.localeCompare(a.d));

  return (
    <div className="flex h-screen w-full overflow-hidden">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden bg-[#0a0a0a]">
        <header className="h-14 border-b border-white/5 flex items-center justify-between px-6 shrink-0">
          <h1 className="text-lg font-bold text-white">日記</h1>
          <button
            onClick={() => setShowAdd(true)}
            className="px-4 py-2 rounded-xl bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] text-white text-sm font-medium hover:opacity-90 flex items-center gap-2"
          >
            <Plus className="w-4 h-4" /> 書く
          </button>
        </header>
        <main className="flex-1 overflow-y-auto p-6">
          <div className="max-w-3xl mx-auto space-y-4">
            {d.length ? (
              d.map((x) => (
                <div
                  key={x.id}
                  className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5 space-y-2"
                >
                  <div className="flex items-center justify-between">
                    <span className="text-xs text-gray-500">{x.d}</span>
                    <span className="text-lg">
                      {moodEmoji[x.moods?.[0] || "neutral"] || "😐"}
                    </span>
                  </div>
                  <p className="text-sm text-gray-200 whitespace-pre-wrap">
                    {x.body}
                  </p>
                  {x.tags && x.tags.length > 0 && (
                    <div className="flex gap-2 pt-1">
                      {x.tags.map((t) => (
                        <span
                          key={t}
                          className="text-[10px] px-2 py-0.5 rounded-full bg-white/5 text-gray-400 border border-white/5"
                        >
                          #{t}
                        </span>
                      ))}
                    </div>
                  )}
                </div>
              ))
            ) : (
              <div className="text-gray-500 text-sm text-center py-12">
                日記がありません
              </div>
            )}
          </div>
        </main>
      </div>

      {showAdd && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60">
          <div className="bg-[#111] border border-white/10 rounded-2xl p-6 w-full max-w-md space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-bold text-white">日記を書く</h3>
              <button
                onClick={() => setShowAdd(false)}
                className="text-gray-400 hover:text-white"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
            <textarea
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1] min-h-[120px]"
              placeholder="今日の出来事、気持ち..."
              value={newBody}
              onChange={(e) => setNewBody(e.target.value)}
            />
            <select
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              value={newMood}
              onChange={(e) => setNewMood(e.target.value)}
            >
              <option value="amazing">🤩 最高</option>
              <option value="good">😊 良い</option>
              <option value="neutral">😐 普通</option>
              <option value="bad">😔 悪い</option>
              <option value="terrible">😢 最悪</option>
            </select>
            <input
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              placeholder="タグ（カンマ区切り）"
              value={newTags}
              onChange={(e) => setNewTags(e.target.value)}
            />
            <button
              onClick={() => {
                if (!newBody.trim()) return;
                addDiary(
                  dk(),
                  newBody,
                  [newMood],
                  newTags
                    .split(",")
                    .map((s) => s.trim())
                    .filter(Boolean)
                );
                toast("日記を保存しました");
                setShowAdd(false);
                setNewBody("");
                setNewTags("");
                rerender();
              }}
              className="w-full py-2 rounded-xl bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] text-white text-sm font-medium hover:opacity-90"
            >
              保存
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
