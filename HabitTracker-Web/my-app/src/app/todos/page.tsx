"use client";

import { useState, useCallback } from "react";
import { store, toggleTodo, deleteTodo, addTodo } from "@/lib/store";
import { useToast } from "@/components/Toast";
import Sidebar from "@/components/Sidebar";
import { Plus, X, Trash2 } from "lucide-react";

export default function TodosPage() {
  const [, forceUpdate] = useState(0);
  const rerender = useCallback(() => forceUpdate((c) => c + 1), []);
  const { toast } = useToast();
  const [showAdd, setShowAdd] = useState(false);
  const [newTitle, setNewTitle] = useState("");
  const [newPriority, setNewPriority] = useState("medium");
  const [newDue, setNewDue] = useState("");

  const t = store.todos();

  return (
    <div className="flex h-screen w-full overflow-hidden">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden bg-[#0a0a0a]">
        <header className="h-14 border-b border-white/5 flex items-center justify-between px-6 shrink-0">
          <h1 className="text-lg font-bold text-white">TODO</h1>
          <button
            onClick={() => setShowAdd(true)}
            className="px-4 py-2 rounded-xl bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] text-white text-sm font-medium hover:opacity-90 flex items-center gap-2"
          >
            <Plus className="w-4 h-4" /> 新規
          </button>
        </header>
        <main className="flex-1 overflow-y-auto p-6">
          <div className="max-w-3xl mx-auto space-y-2">
            {t.length ? (
              t.map((x) => (
                <div
                  key={x.id}
                  className="flex items-center gap-3 p-3 rounded-lg bg-white/5 border border-white/[0.08] hover:-translate-y-0.5 transition"
                >
                  <input
                    type="checkbox"
                    checked={x.dn}
                    onChange={() => {
                      toggleTodo(x.id);
                      rerender();
                    }}
                    className="w-5 h-5 accent-[#45B7D1] cursor-pointer"
                  />
                  <span
                    className={`flex-1 text-sm ${
                      x.dn ? "line-through text-gray-500" : "text-white"
                    }`}
                  >
                    {x.t}
                  </span>
                  <span
                    className={`text-xs px-2 py-0.5 rounded-full border ${
                      x.p === "high"
                        ? "text-red-400 border-red-400/30"
                        : x.p === "medium"
                        ? "text-orange-400 border-orange-400/30"
                        : "text-gray-400 border-gray-400/30"
                    }`}
                  >
                    {x.p}
                  </span>
                  {x.due && (
                    <span className="text-xs text-gray-500">{x.due}</span>
                  )}
                  <button
                    onClick={() => {
                      deleteTodo(x.id);
                      rerender();
                    }}
                    className="text-gray-500 hover:text-red-400"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>
              ))
            ) : (
              <div className="text-gray-500 text-sm text-center py-12">
                TODOがありません
              </div>
            )}
          </div>
        </main>
      </div>

      {showAdd && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60">
          <div className="bg-[#111] border border-white/10 rounded-2xl p-6 w-full max-w-md space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-bold text-white">新しいTODO</h3>
              <button
                onClick={() => setShowAdd(false)}
                className="text-gray-400 hover:text-white"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
            <input
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              placeholder="タイトル"
              value={newTitle}
              onChange={(e) => setNewTitle(e.target.value)}
            />
            <select
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              value={newPriority}
              onChange={(e) => setNewPriority(e.target.value)}
            >
              <option value="low">低</option>
              <option value="medium">中</option>
              <option value="high">高</option>
            </select>
            <input
              type="date"
              className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
              value={newDue}
              onChange={(e) => setNewDue(e.target.value)}
            />
            <button
              onClick={() => {
                if (!newTitle.trim()) return;
                addTodo(newTitle, newPriority, newDue || null);
                toast("TODOを追加しました");
                setShowAdd(false);
                setNewTitle("");
                setNewDue("");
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
