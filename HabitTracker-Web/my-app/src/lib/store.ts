"use client";

import type {
  Habit, HabitRecord, Todo, DiaryEntry, Profile,
  RunningSession, RunningTrainingPlan,
  PianoPracticePlan, PianoTargetPiece, PianoBasicExercise, PianoPracticeStep, PianoDailyLog,
  MangaReadingPlan, MangaVolume, MangaReadingLog,
  BucketListItem, LiquidSelfContext, LiquidSelfEntry,
  SecretZoneEntry, SecretZoneNote,
  WorkoutRecord, DailyReflection, ScholarshipTodo,
  BackupPayload,
} from "./types";

const LS = {
  get<T>(k: string, fallback: T): T {
    try {
      const v = localStorage.getItem(k);
      return v ? (JSON.parse(v) as T) : fallback;
    } catch {
      return fallback;
    }
  },
  set<T>(k: string, v: T) {
    localStorage.setItem(k, JSON.stringify(v));
  },
};

const KEYS = {
  habits: "hw_h",
  records: "hw_r",
  todos: "hw_t",
  profile: "hw_p",
  diary: "hw_d",
  runSessions: "hw_rs",
  runPlans: "hw_rp",
  pianoPlans: "hw_pp",
  pianoPieces: "hw_ppcs",
  pianoExercises: "hw_pex",
  pianoSteps: "hw_pst",
  pianoLogs: "hw_plg",
  mangaPlans: "hw_mp",
  mangaVolumes: "hw_mv",
  mangaLogs: "hw_ml",
  bucketList: "hw_bl",
  liquidContexts: "hw_lc",
  liquidEntries: "hw_le",
  secretZoneEntries: "hw_sze",
  secretZoneNotes: "hw_szn",
  workoutRecords: "hw_wr",
  dailyReflections: "hw_dr",
  scholarshipTodos: "hw_st",
};

function uid(): string {
  if (typeof crypto !== "undefined" && crypto.randomUUID) {
    return crypto.randomUUID();
  }
  return "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0;
    const v = c === "x" ? r : (r & 0x3) | 0x8;
    return v.toString(16);
  });
}

function isUUID(id: string): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id);
}

function migrateIds() {
  const migrateItem = (x: any) => ({ ...x, id: isUUID(x.id) ? x.id : uid() });
  const migrateRecord = (x: any) => ({
    ...x,
    id: isUUID(x.id) ? x.id : uid(),
    h: isUUID(x.h) ? x.h : uid(),
  });
  LS.set(KEYS.habits, LS.get(KEYS.habits, []).map(migrateItem));
  LS.set(KEYS.records, LS.get(KEYS.records, []).map(migrateRecord));
  LS.set(KEYS.todos, LS.get(KEYS.todos, []).map(migrateItem));
  LS.set(KEYS.diary, LS.get(KEYS.diary, []).map(migrateItem));
}

function td(): string {
  return new Date().toISOString().slice(0, 10);
}

export function addDays(d: string | Date, n: number): Date {
  const x = new Date(d);
  x.setDate(x.getDate() + n);
  return x;
}

export function dk(d: Date = new Date()): string {
  return d.toISOString().slice(0, 10);
}

// --- Store API ---

export const store = {
  habits: (): Habit[] => LS.get(KEYS.habits, []),
  setHabits: (v: Habit[]) => LS.set(KEYS.habits, v),
  records: (): HabitRecord[] => LS.get(KEYS.records, []),
  setRecords: (v: HabitRecord[]) => LS.set(KEYS.records, v),
  todos: (): Todo[] => LS.get(KEYS.todos, []),
  setTodos: (v: Todo[]) => LS.set(KEYS.todos, v),
  profile: (): Profile =>
    LS.get(KEYS.profile, {
      n: "ユーザー",
      e: "👤",
      t: "",
      xp: 0,
    }),
  setProfile: (v: Profile) => LS.set(KEYS.profile, v),
  diary: (): DiaryEntry[] => LS.get(KEYS.diary, []),
  setDiary: (v: DiaryEntry[]) => LS.set(KEYS.diary, v),

  runSessions: (): RunningSession[] => LS.get(KEYS.runSessions, []),
  setRunSessions: (v: RunningSession[]) => LS.set(KEYS.runSessions, v),
  runPlans: (): RunningTrainingPlan[] => LS.get(KEYS.runPlans, []),
  setRunPlans: (v: RunningTrainingPlan[]) => LS.set(KEYS.runPlans, v),

  pianoPlans: (): PianoPracticePlan[] => LS.get(KEYS.pianoPlans, []),
  setPianoPlans: (v: PianoPracticePlan[]) => LS.set(KEYS.pianoPlans, v),
  pianoPieces: (): PianoTargetPiece[] => LS.get(KEYS.pianoPieces, []),
  setPianoPieces: (v: PianoTargetPiece[]) => LS.set(KEYS.pianoPieces, v),
  pianoExercises: (): PianoBasicExercise[] => LS.get(KEYS.pianoExercises, []),
  setPianoExercises: (v: PianoBasicExercise[]) => LS.set(KEYS.pianoExercises, v),
  pianoSteps: (): PianoPracticeStep[] => LS.get(KEYS.pianoSteps, []),
  setPianoSteps: (v: PianoPracticeStep[]) => LS.set(KEYS.pianoSteps, v),
  pianoLogs: (): PianoDailyLog[] => LS.get(KEYS.pianoLogs, []),
  setPianoLogs: (v: PianoDailyLog[]) => LS.set(KEYS.pianoLogs, v),

  mangaPlans: (): MangaReadingPlan[] => LS.get(KEYS.mangaPlans, []),
  setMangaPlans: (v: MangaReadingPlan[]) => LS.set(KEYS.mangaPlans, v),
  mangaVolumes: (): MangaVolume[] => LS.get(KEYS.mangaVolumes, []),
  setMangaVolumes: (v: MangaVolume[]) => LS.set(KEYS.mangaVolumes, v),
  mangaLogs: (): MangaReadingLog[] => LS.get(KEYS.mangaLogs, []),
  setMangaLogs: (v: MangaReadingLog[]) => LS.set(KEYS.mangaLogs, v),

  bucketList: (): BucketListItem[] => LS.get(KEYS.bucketList, []),
  setBucketList: (v: BucketListItem[]) => LS.set(KEYS.bucketList, v),

  liquidContexts: (): LiquidSelfContext[] => LS.get(KEYS.liquidContexts, []),
  setLiquidContexts: (v: LiquidSelfContext[]) => LS.set(KEYS.liquidContexts, v),
  liquidEntries: (): LiquidSelfEntry[] => LS.get(KEYS.liquidEntries, []),
  setLiquidEntries: (v: LiquidSelfEntry[]) => LS.set(KEYS.liquidEntries, v),

  secretZoneEntries: (): SecretZoneEntry[] => LS.get(KEYS.secretZoneEntries, []),
  setSecretZoneEntries: (v: SecretZoneEntry[]) => LS.set(KEYS.secretZoneEntries, v),
  secretZoneNotes: (): SecretZoneNote[] => LS.get(KEYS.secretZoneNotes, []),
  setSecretZoneNotes: (v: SecretZoneNote[]) => LS.set(KEYS.secretZoneNotes, v),

  workoutRecords: (): WorkoutRecord[] => LS.get(KEYS.workoutRecords, []),
  setWorkoutRecords: (v: WorkoutRecord[]) => LS.set(KEYS.workoutRecords, v),

  dailyReflections: (): DailyReflection[] => LS.get(KEYS.dailyReflections, []),
  setDailyReflections: (v: DailyReflection[]) => LS.set(KEYS.dailyReflections, v),

  scholarshipTodos: (): ScholarshipTodo[] => LS.get(KEYS.scholarshipTodos, []),
  setScholarshipTodos: (v: ScholarshipTodo[]) => LS.set(KEYS.scholarshipTodos, v),
};

// --- Helpers ---

export function calcStreak(hid: string, recs: HabitRecord[]): number {
  const r = recs
    .filter((x) => x.h === hid)
    .map((x) => x.d)
    .sort()
    .reverse();
  if (!r.length) return 0;
  let s = 1;
  for (let i = 0; i < r.length - 1; i++) {
    const a = new Date(r[i]);
    const b = new Date(r[i + 1]);
    if ((a.getTime() - b.getTime()) / 86400000 === 1) s++;
    else break;
  }
  const last = new Date(r[0]);
  if ((new Date().getTime() - last.getTime()) / 86400000 > 1.5) return 0;
  return s;
}

export function isSch(h: Habit, dstr: string): boolean {
  const d = new Date(dstr);
  const w = d.getDay();
  if (h.td && h.td.length) return h.td.includes(w);
  return true;
}

export function xpFor(streak: number): number {
  return 10 + (streak || 0) * 2;
}

export function weekRate(): number {
  const h = store.habits();
  const r = store.records();
  const s = addDays(new Date(), -new Date().getDay());
  let tot = 0,
    dn = 0;
  for (let i = 0; i < 7; i++) {
    const ds = dk(addDays(s, i));
    h.forEach((x) => {
      if (isSch(x, ds)) {
        tot++;
        if (r.some((y) => y.h === x.id && y.d === ds)) dn++;
      }
    });
  }
  return tot > 0 ? Math.round((dn / tot) * 100) : 0;
}

export function todayStr() {
  return td();
}

export function exportPayload(): BackupPayload {
  return {
    version: 2,
    exportedAt: new Date().toISOString(),
    source: "web",
    habits: store.habits().map((x) => ({
      id: x.id,
      name: x.n,
      emoji: x.e || "📝",
      category: x.cat || "Other",
      targetDays: x.td || [],
      color: x.color || "#45B7D1",
    } as any)),
    records: store.records().map((x) => ({
      id: x.id,
      habitId: x.h,
      date: x.d,
      completed: x.completed,
    } as any)),
    todos: store.todos().map((x) => ({
      id: x.id,
      title: x.t,
      isCompleted: !!x.dn,
      priority: x.p || "medium",
      dueDate: x.due || null,
    } as any)),
    diary: store.diary().map((x) => ({
      id: x.id,
      date: x.d,
      body: x.body || "",
      moods: x.moods || [],
      tags: x.tags || [],
    } as any)),
    profile: {
      name: store.profile().n || "User",
      emoji: store.profile().e || "👤",
      tagline: store.profile().t || "",
      xp: store.profile().xp || 0,
    } as any,
    runSessions: store.runSessions(),
    runPlans: store.runPlans(),
    pianoPlans: store.pianoPlans(),
    pianoPieces: store.pianoPieces(),
    pianoExercises: store.pianoExercises(),
    pianoSteps: store.pianoSteps(),
    pianoLogs: store.pianoLogs(),
    mangaPlans: store.mangaPlans(),
    mangaVolumes: store.mangaVolumes(),
    mangaLogs: store.mangaLogs(),
    bucketList: store.bucketList(),
    liquidContexts: store.liquidContexts(),
    liquidEntries: store.liquidEntries(),
    secretZoneEntries: store.secretZoneEntries(),
    secretZoneNotes: store.secretZoneNotes(),
    workoutRecords: store.workoutRecords(),
    dailyReflections: store.dailyReflections(),
    scholarshipTodos: store.scholarshipTodos(),
  };
}

export function importPayload(data: BackupPayload) {
  if (!data.version) return;
  if (data.habits) {
    store.setHabits(
      data.habits.map((x: any) => ({
        id: x.id || uid(),
        n: x.name || x.n || "",
        e: x.emoji || x.e || "📝",
        cat: x.category || x.cat || "Other",
        td: x.targetDays || x.td || [],
        color: x.color || "#45B7D1",
      }))
    );
  }
  if (data.records) {
    store.setRecords(
      data.records.map((x: any) => ({
        id: x.id || uid(),
        h: x.habitId || x.h || "",
        d: x.date || x.d || td(),
        completed: x.completed ?? true,
      }))
    );
  }
  if (data.todos) {
    store.setTodos(
      data.todos.map((x: any) => ({
        id: x.id || uid(),
        t: x.title || x.t || "",
        dn: !!(x.isCompleted || x.dn),
        p: x.priority || x.p || "medium",
        due: x.dueDate || x.due || null,
      }))
    );
  }
  if (data.diary) {
    store.setDiary(
      data.diary.map((x: any) => ({
        id: x.id || uid(),
        d: x.date || x.d || td(),
        body: x.body || "",
        moods: x.moods || [],
        tags: x.tags || [],
      }))
    );
  }
  if (data.profile) {
    const prof = data.profile as any;
    store.setProfile({
      n: prof.name || prof.n || "User",
      e: prof.emoji || prof.e || "👤",
      t: prof.tagline || prof.t || "",
      xp: prof.xp || 0,
    });
  }

  // Extended models
  if (data.runSessions) store.setRunSessions(data.runSessions.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.runPlans) store.setRunPlans(data.runPlans.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.pianoPlans) store.setPianoPlans(data.pianoPlans.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.pianoPieces) store.setPianoPieces(data.pianoPieces.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.pianoExercises) store.setPianoExercises(data.pianoExercises.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.pianoSteps) store.setPianoSteps(data.pianoSteps.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.pianoLogs) store.setPianoLogs(data.pianoLogs.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.mangaPlans) store.setMangaPlans(data.mangaPlans.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.mangaVolumes) store.setMangaVolumes(data.mangaVolumes.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.mangaLogs) store.setMangaLogs(data.mangaLogs.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.bucketList) store.setBucketList(data.bucketList.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.liquidContexts) store.setLiquidContexts(data.liquidContexts.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.liquidEntries) store.setLiquidEntries(data.liquidEntries.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.secretZoneEntries) store.setSecretZoneEntries(data.secretZoneEntries.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.secretZoneNotes) store.setSecretZoneNotes(data.secretZoneNotes.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.workoutRecords) store.setWorkoutRecords(data.workoutRecords.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.dailyReflections) store.setDailyReflections(data.dailyReflections.map((x) => ({ ...x, id: x.id || uid() })));
  if (data.scholarshipTodos) store.setScholarshipTodos(data.scholarshipTodos.map((x) => ({ ...x, id: x.id || uid() })));
}

// --- Sync ---

export const BASE_URL = (
  (typeof window !== "undefined" && localStorage.getItem("sync_url")) ||
  "http://192.168.1.102:8766"
).replace(/\/$/, "");

export const SYNC_USER_ID =
  (typeof window !== "undefined" && localStorage.getItem("sync_user_id")) ||
  (() => {
    const id = "habittracker-default";
    if (typeof window !== "undefined") localStorage.setItem("sync_user_id", id);
    return id;
  })();

export const SYNC_ENDPOINT = `${BASE_URL}/sync/${SYNC_USER_ID}`;

export function setSyncUrl(u: string) {
  if (typeof window !== "undefined") localStorage.setItem("sync_url", u);
}

export function setSyncUserId(id: string) {
  if (typeof window !== "undefined") {
    localStorage.setItem("sync_user_id", id);
    location.reload();
  }
}

export async function syncPush() {
  try {
    const res = await fetch(SYNC_ENDPOINT, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Source": "web",
      },
      body: JSON.stringify(exportPayload()),
    });
    return res.ok;
  } catch {
    return false;
  }
}

export async function syncPull() {
  try {
    const res = await fetch(SYNC_ENDPOINT);
    if (!res.ok) return false;
    const data: BackupPayload = await res.json();
    if (!data.version) return false;
    importPayload(data);
    return true;
  } catch {
    return false;
  }
}

export async function autoSync() {
  await syncPull();
  await syncPush();
}

// --- Mutations ---

export function toggleHabit(hid: string) {
  const h = store.habits().find((x) => x.id === hid);
  if (!h) return;
  const t = td();
  const r = store.records();
  const done = r.some((x) => x.h === hid && x.d === t);
  if (done) {
    store.setRecords(r.filter((x) => !(x.h === hid && x.d === t)));
  } else {
    const streak = calcStreak(hid, r);
    const xp = xpFor(streak);
    store.setRecords([...r, { id: uid(), h: hid, d: t, completed: true }]);
    const p = store.profile();
    p.xp = (p.xp || 0) + xp;
    store.setProfile(p);
  }
}

export function toggleTodo(id: string) {
  store.setTodos(
    store.todos().map((x) =>
      x.id === id ? { ...x, dn: !x.dn, completedAt: !x.dn ? new Date().toISOString() : undefined } : x
    )
  );
}

export function deleteTodo(id: string) {
  store.setTodos(store.todos().filter((x) => x.id !== id));
}

export function addHabit(n: string, e: string, cat: string, tdays: number[]) {
  store.setHabits([
    ...store.habits(),
    {
      id: uid(),
      n,
      e,
      cat: cat || "その他",
      td: tdays || [1, 2, 3, 4, 5],
      color: "#45B7D1",
    },
  ]);
}

export function addTodo(t: string, p: string, due: string | null) {
  store.setTodos([
    ...store.todos(),
    { id: uid(), t, p: p || "medium", due, dn: false },
  ]);
}

export function addDiary(d: string, body: string, moods?: string[], tags?: string[]) {
  store.setDiary([
    ...store.diary(),
    { id: uid(), d, body, moods: moods || [], tags: tags || [] },
  ]);
}

export function seed() {
  migrateIds();
  const h = store.habits();
  if (!h.length) {
    store.setHabits([
      { id: uid(), n: "Morning Stretch", e: "🧘", cat: "Health", td: [1, 2, 3, 4, 5] },
      { id: uid(), n: "Read Book", e: "📚", cat: "Study", td: [1, 2, 3, 4, 5, 6, 0] },
      { id: uid(), n: "Drink Water", e: "💧", cat: "Health", td: [1, 2, 3, 4, 5, 6, 0] },
    ]);
    store.setTodos([
      { id: uid(), t: "Setup HabitTracker Web", p: "high", dn: true, due: null },
      { id: uid(), t: "Try adding a new habit", p: "medium", dn: false, due: null },
    ]);
    store.setProfile({ n: "ユーザー", e: "👤", t: "", xp: 0 });
  }
}

export function exportData() {
  const payload = exportPayload();
  const blob = new Blob([JSON.stringify(payload, null, 2)], { type: "application/json" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = `habittracker_backup_${td()}.json`;
  a.click();
  URL.revokeObjectURL(url);
}

export function importData(file: File) {
  return new Promise<void>((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = (e) => {
      try {
        const data = JSON.parse(e.target?.result as string);
        if (!data.version) {
          reject(new Error("未対応のファイル形式です"));
          return;
        }
        importPayload(data);
        resolve();
      } catch (err) {
        reject(err);
      }
    };
    reader.readAsText(file);
  });
}

export function resetAll() {
  Object.values(KEYS).forEach((k) => localStorage.removeItem(k));
}
