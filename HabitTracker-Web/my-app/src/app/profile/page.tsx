"use client";

import { useState, useCallback, useEffect } from "react";
import {
  store,
  exportData,
  importData,
  syncPush,
  syncPull,
  setSyncUrl,
  setSyncUserId,
  BASE_URL,
  SYNC_USER_ID,
} from "@/lib/store";
import { useToast } from "@/components/Toast";
import Sidebar from "@/components/Sidebar";
import {
  Download,
  Upload,
  ArrowDownCircle,
  ArrowUpCircle,
  Wifi,
  Zap,
  Trophy,
  Flame,
  CheckCircle,
} from "lucide-react";

export default function ProfilePage() {
  const [, forceUpdate] = useState(0);
  const rerender = useCallback(() => forceUpdate((c) => c + 1), []);
  const { toast } = useToast();
  const [serverUrl, setServerUrl] = useState(BASE_URL);
  const [userId, setUserId] = useState(SYNC_USER_ID);
  const [syncing, setSyncing] = useState(false);
  const [importFile, setImportFile] = useState<File | null>(null);

  const p = store.profile();
  const lv = Math.floor((p.xp || 0) / 100) + 1;

  return (
    <div className="flex h-screen w-full overflow-hidden">
      <Sidebar />
      <div className="flex-1 flex flex-col overflow-hidden bg-[#0a0a0a]">
        <header className="h-14 border-b border-white/5 flex items-center justify-between px-6 shrink-0">
          <h1 className="text-lg font-bold text-white">プロフィール</h1>
        </header>
        <main className="flex-1 overflow-y-auto p-6">
          <div className="max-w-2xl mx-auto space-y-6">
            {/* Profile Card */}
            <div className="bg-gradient-to-br from-[#45B7D1] to-[#FF8E53] rounded-2xl p-6 text-white">
              <div className="flex items-center gap-4">
                <div className="w-16 h-16 rounded-full bg-white/20 flex items-center justify-center text-3xl">
                  {p.e}
                </div>
                <div>
                  <div className="text-xl font-bold">{p.n}</div>
                  <div className="text-sm opacity-80">
                    Lv.{lv} • {p.xp || 0} XP
                  </div>
                </div>
              </div>
              <div className="mt-4 grid grid-cols-3 gap-3">
                <Stat icon={CheckCircle} label="達成" value={store.records().length} />
                <Stat icon={Flame} label="連続" value={Math.max(0, ...store.habits().map(h => {
                  const r = store.records().filter(x => x.h === h.id).map(x => x.d).sort().reverse();
                  if (!r.length) return 0;
                  let s = 1;
                  for (let i = 0; i < r.length - 1; i++) {
                    const a = new Date(r[i]), b = new Date(r[i+1]);
                    if ((a.getTime() - b.getTime()) / 86400000 === 1) s++; else break;
                  }
                  return s;
                }))} />
                <Stat icon={Trophy} label="レベル" value={lv} />
              </div>
            </div>

            {/* Data Sync */}
            <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5 space-y-4">
              <h2 className="text-base font-bold text-white">データ管理</h2>
              <div className="grid grid-cols-2 gap-3">
                <button
                  onClick={() => {
                    exportData();
                    toast("バックアップをダウンロードしました");
                  }}
                  className="flex items-center justify-center gap-2 px-4 py-3 rounded-xl bg-[#45B7D1]/15 text-[#45B7D1] text-sm font-medium hover:bg-[#45B7D1]/25 transition"
                >
                  <Upload className="w-4 h-4" /> エクスポート
                </button>
                <label className="flex items-center justify-center gap-2 px-4 py-3 rounded-xl bg-[#FF8E53]/15 text-[#FF8E53] text-sm font-medium hover:bg-[#FF8E53]/25 transition cursor-pointer">
                  <Download className="w-4 h-4" /> インポート
                  <input
                    type="file"
                    accept=".json"
                    className="hidden"
                    onChange={async (e) => {
                      const f = e.target.files?.[0];
                      if (!f) return;
                      try {
                        await importData(f);
                        toast("データを復元しました");
                        rerender();
                      } catch (err: any) {
                        toast("インポート失敗: " + err.message);
                      }
                    }}
                  />
                </label>
              </div>
            </div>

            {/* WiFi Sync */}
            <div className="bg-white/5 backdrop-blur-md border border-white/[0.08] rounded-xl p-5 space-y-4">
              <h2 className="text-base font-bold text-white flex items-center gap-2">
                <Wifi className="w-4 h-4 text-emerald-400" />
                WiFi自動同期
              </h2>
              <div className="space-y-2">
                <input
                  className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
                  placeholder="サーバーURL"
                  value={serverUrl}
                  onChange={(e) => setServerUrl(e.target.value)}
                />
                <input
                  className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-2 text-white text-sm focus:outline-none focus:border-[#45B7D1]"
                  placeholder="User ID"
                  value={userId}
                  onChange={(e) => setUserId(e.target.value)}
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <button
                  onClick={async () => {
                    setSyncUrl(serverUrl);
                    setSyncUserId(userId);
                    setSyncing(true);
                    const ok = await syncPull();
                    setSyncing(false);
                    toast(ok ? "WiFi同期: ダウンロード完了" : "同期に失敗しました");
                    if (ok) rerender();
                  }}
                  disabled={syncing}
                  className="flex items-center justify-center gap-2 px-4 py-3 rounded-xl bg-emerald-500/15 text-emerald-400 text-sm font-medium hover:bg-emerald-500/25 transition disabled:opacity-50"
                >
                  <ArrowDownCircle className="w-4 h-4" /> 受信
                </button>
                <button
                  onClick={async () => {
                    setSyncUrl(serverUrl);
                    setSyncUserId(userId);
                    setSyncing(true);
                    const ok = await syncPush();
                    setSyncing(false);
                    toast(ok ? "WiFi同期: アップロード完了" : "同期に失敗しました");
                  }}
                  disabled={syncing}
                  className="flex items-center justify-center gap-2 px-4 py-3 rounded-xl bg-blue-500/15 text-blue-400 text-sm font-medium hover:bg-blue-500/25 transition disabled:opacity-50"
                >
                  <ArrowUpCircle className="w-4 h-4" /> 送信
                </button>
              </div>
              {syncing && (
                <div className="flex items-center gap-2 text-xs text-gray-400">
                  <div className="w-4 h-4 border-2 border-white/20 border-t-[#45B7D1] rounded-full animate-spin" />
                  同期中...
                </div>
              )}
              <p className="text-xs text-gray-500">
                MacのIPアドレスを確認して http://IP:8766 を入力
              </p>
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}

function Stat({
  icon: Icon,
  label,
  value,
}: {
  icon: React.ComponentType<{ className?: string }>;
  label: string;
  value: number;
}) {
  return (
    <div className="bg-white/10 rounded-lg p-3 text-center">
      <Icon className="w-4 h-4 mx-auto mb-1 text-white/80" />
      <div className="text-lg font-bold">{value}</div>
      <div className="text-[10px] opacity-70">{label}</div>
    </div>
  );
}
