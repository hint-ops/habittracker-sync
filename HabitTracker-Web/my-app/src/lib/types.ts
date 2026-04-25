export interface Habit {
  id: string;
  n: string;
  e: string;
  cat: string;
  td: number[];
  color?: string;
  memo?: string;
  scheduleType?: string;
  intervalDays?: number;
  intervalAnchor?: string;
  frequencyCount?: number;
  frequencyPeriod?: string;
  specificDates?: string[];
  monthlyWeekdayJSON?: string;
  additionalDates?: string[];
  excludedDates?: string[];
  isPaused?: boolean;
}

export interface HabitRecord {
  id: string;
  h: string;
  d: string;
  completed: boolean;
}

export interface Todo {
  id: string;
  t: string;
  dn: boolean;
  p: string;
  due: string | null;
  memo?: string;
  category?: string;
  completedAt?: string;
}

export interface DiaryEntry {
  id: string;
  d: string;
  body: string;
  moods?: string[];
  tags?: string[];
}

export interface Profile {
  n: string;
  e: string;
  t: string;
  xp: number;
}

export interface RunningSession {
  id: string;
  startDate: string;
  endDate: string;
  duration: number;
  totalDistance: number;
  elevationGain: number;
  elevationLoss: number;
  calories: number;
  avgHeartRate: number;
  maxHeartRate: number;
  steps: number;
  notes: string;
  weather: string;
  activityTypeRaw: string;
  routeData?: string;
  splitsData?: string;
}

export interface RunningTrainingPlan {
  id: string;
  name: string;
  targetDistanceMeters: number;
  targetDurationSeconds: number;
  baselineDistanceMeters: number;
  baselineDurationSeconds: number;
  startDate: string;
  endDate: string;
  scheduleJSON: string;
  isActive: boolean;
  isCompleted: boolean;
  currentWeek: number;
}

export interface PianoPracticePlan {
  id: string;
  name: string;
  isActive: boolean;
  linkedHabitId?: string;
}

export interface PianoTargetPiece {
  id: string;
  planId: string;
  title: string;
  composer?: string;
  difficulty?: string;
  isCompleted: boolean;
  order: number;
}

export interface PianoBasicExercise {
  id: string;
  planId: string;
  name: string;
  categoryRawValue: string;
  durationMinutes: number;
  frequencyPerWeek: number;
  isActive: boolean;
  order: number;
}

export interface PianoPracticeStep {
  id: string;
  planId: string;
  title: string;
  descriptionText?: string;
  isCompleted: boolean;
  order: number;
}

export interface PianoDailyLog {
  id: string;
  date: string;
  exercisedItems: string[];
  practicedPieces: string[];
  durationMinutes: number;
  notes?: string;
}

export interface MangaReadingPlan {
  id: string;
  name: string;
  author?: string;
  startDate: string;
  targetEndDate?: string;
  isActive: boolean;
  dailyTargetVolumes: number;
  linkedHabitId?: string;
}

export interface MangaVolume {
  id: string;
  planId: string;
  volumeNumber: number;
  title?: string;
  isCompleted: boolean;
  completedDate?: string;
  order: number;
  totalEpisodes: number;
  completedEpisodes: number;
}

export interface MangaReadingLog {
  id: string;
  planId: string;
  date: string;
  volumeNumbers: number[];
  notes?: string;
  durationMinutes: number;
}

export interface BucketListItem {
  id: string;
  title: string;
  details: string;
  isCompleted: boolean;
  createdAt: string;
  targetDate?: string;
  completedAt?: string;
  priority: number;
  category: string;
}

export interface LiquidSelfContext {
  id: string;
  name: string;
  colorHex: string;
  order: number;
}

export interface LiquidSelfEntry {
  id: string;
  date: string;
  contextId: string;
  moodRawValue: string;
  energy: number;
  notes: string;
}

export interface SecretZoneEntry {
  id: string;
  date: string;
  title: string;
  content: string;
  moodRawValue: string;
}

export interface SecretZoneNote {
  id: string;
  entryId: string;
  content: string;
  createdAt: string;
}

export interface WorkoutRecord {
  id: string;
  date: string;
  typeRawValue: string;
  durationMinutes: number;
  calories: number;
  notes?: string;
}

export interface DailyReflection {
  id: string;
  date: string;
  wins: string[];
  improvements: string[];
  gratitude: string[];
  tomorrowsGoal: string;
}

export interface ScholarshipTodo {
  id: string;
  title: string;
  deadline?: string;
  statusRawValue: string;
  amount?: number;
  url?: string;
  notes?: string;
  isCompleted: boolean;
}

export interface BackupPayload {
  version: number;
  exportedAt: string;
  source: string;
  habits: Habit[];
  records: HabitRecord[];
  todos: Todo[];
  diary: DiaryEntry[];
  profile: Profile;
  // Extended sync models
  runSessions?: RunningSession[];
  runPlans?: RunningTrainingPlan[];
  pianoPlans?: PianoPracticePlan[];
  pianoPieces?: PianoTargetPiece[];
  pianoExercises?: PianoBasicExercise[];
  pianoSteps?: PianoPracticeStep[];
  pianoLogs?: PianoDailyLog[];
  mangaPlans?: MangaReadingPlan[];
  mangaVolumes?: MangaVolume[];
  mangaLogs?: MangaReadingLog[];
  bucketList?: BucketListItem[];
  liquidContexts?: LiquidSelfContext[];
  liquidEntries?: LiquidSelfEntry[];
  secretZoneEntries?: SecretZoneEntry[];
  secretZoneNotes?: SecretZoneNote[];
  workoutRecords?: WorkoutRecord[];
  dailyReflections?: DailyReflection[];
  scholarshipTodos?: ScholarshipTodo[];
}
