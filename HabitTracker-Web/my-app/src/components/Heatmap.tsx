"use client";

import { store, dk, addDays } from "@/lib/store";

export default function Heatmap({ hid }: { hid?: string }) {
  const map: Record<string, number> = {};
  for (let i = 0; i < 90; i++) {
    map[dk(addDays(new Date(), -i))] = 0;
  }
  const r = store.records();
  (hid ? r.filter((x) => x.h === hid) : r).forEach((x) => {
    if (map[x.d] !== undefined) map[x.d]++;
  });
  const weeks: [string, number][][] = [];
  const entries = Object.entries(map).sort((a, b) => a[0].localeCompare(b[0]));
  for (let i = 0; i < entries.length; i += 7) {
    weeks.push(entries.slice(i, i + 7) as [string, number][]);
  }
  let maxv = 0;
  Object.values(map).forEach((v) => {
    if (v > maxv) maxv = v;
  });
  return (
    <div className="flex gap-1">
      {weeks.map((w, wi) => (
        <div key={wi} className="flex flex-col gap-1">
          {w.map(([d, v]) => {
            let bg = "rgba(255,255,255,0.03)";
            if (v > 0)
              bg = `rgba(69,183,209,${Math.max(0.25, Math.min(1, (v / (maxv || 1)) * 0.8 + 0.2))})`;
            return (
              <div
                key={d}
                className="w-[14px] h-[14px] rounded-[3px]"
                style={{ background: bg }}
                title={`${d}: ${v}回`}
              />
            );
          })}
        </div>
      ))}
    </div>
  );
}
