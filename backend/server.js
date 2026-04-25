const express = require('express');
const cors = require('cors');
const sqlite3 = require('sqlite3').verbose();
const { v4: uuidv4 } = require('uuid');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;
const DATA_DIR = process.env.DATA_DIR || path.join(__dirname, 'data');

// Ensure data directory exists
if (!fs.existsSync(DATA_DIR)) {
    fs.mkdirSync(DATA_DIR, { recursive: true });
}

// Middleware
app.use(cors());
app.use(express.json({ limit: '50mb' }));

// Initialize SQLite database
const dbPath = path.join(DATA_DIR, 'habittracker.db');
const db = new sqlite3.Database(dbPath, (err) => {
    if (err) {
        console.error('Database open error:', err);
    } else {
        console.log('Connected to SQLite database');
        initDatabase();
    }
});

function initDatabase() {
    const tables = [
        `CREATE TABLE IF NOT EXISTS users (
            id TEXT PRIMARY KEY,
            name TEXT DEFAULT 'User',
            emoji TEXT DEFAULT '👤',
            tagline TEXT,
            xp INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )`,
        `CREATE TABLE IF NOT EXISTS habits (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            emoji TEXT DEFAULT '📝',
            category TEXT DEFAULT 'Other',
            target_days TEXT DEFAULT '[0,1,2,3,4,5,6]',
            color TEXT DEFAULT '#45B7D1',
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS habit_records (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            habit_id TEXT NOT NULL,
            date TEXT NOT NULL,
            completed INTEGER DEFAULT 1,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id),
            FOREIGN KEY (habit_id) REFERENCES habits(id)
        )`,
        `CREATE TABLE IF NOT EXISTS todos (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            title TEXT NOT NULL,
            is_completed INTEGER DEFAULT 0,
            priority TEXT DEFAULT 'medium',
            category TEXT DEFAULT 'other',
            due_date TEXT,
            completed_at TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS diary_entries (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            date TEXT NOT NULL,
            content TEXT DEFAULT '',
            moods TEXT DEFAULT '[]',
            tags TEXT DEFAULT '[]',
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS run_sessions (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            start_date TEXT,
            end_date TEXT,
            duration REAL DEFAULT 0,
            total_distance REAL DEFAULT 0,
            elevation_gain REAL DEFAULT 0,
            elevation_loss REAL DEFAULT 0,
            calories REAL DEFAULT 0,
            avg_heart_rate REAL DEFAULT 0,
            max_heart_rate REAL DEFAULT 0,
            steps INTEGER DEFAULT 0,
            notes TEXT DEFAULT '',
            weather TEXT DEFAULT '',
            activity_type_raw TEXT DEFAULT 'running',
            route_data TEXT,
            splits_data TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS run_plans (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            target_distance_meters REAL DEFAULT 0,
            target_duration_seconds REAL DEFAULT 0,
            baseline_distance_meters REAL DEFAULT 0,
            baseline_duration_seconds REAL DEFAULT 0,
            start_date TEXT,
            end_date TEXT,
            schedule_json TEXT,
            is_active INTEGER DEFAULT 1,
            is_completed INTEGER DEFAULT 0,
            current_week INTEGER DEFAULT 1,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS piano_plans (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            is_active INTEGER DEFAULT 1,
            linked_habit_id TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS piano_pieces (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            plan_id TEXT NOT NULL,
            title TEXT NOT NULL,
            composer TEXT,
            difficulty TEXT,
            is_completed INTEGER DEFAULT 0,
            order_idx INTEGER DEFAULT 0,
            notes TEXT,
            target_date TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS piano_exercises (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            plan_id TEXT NOT NULL,
            name TEXT NOT NULL,
            category_raw_value TEXT DEFAULT 'scales',
            duration_minutes INTEGER DEFAULT 15,
            frequency_per_week INTEGER DEFAULT 7,
            is_active INTEGER DEFAULT 1,
            order_idx INTEGER DEFAULT 0,
            notes TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS piano_steps (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            plan_id TEXT NOT NULL,
            title TEXT NOT NULL,
            description_text TEXT,
            is_completed INTEGER DEFAULT 0,
            order_idx INTEGER DEFAULT 0,
            target_date TEXT,
            completed_date TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS piano_logs (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            date TEXT,
            exercised_items TEXT DEFAULT '[]',
            practiced_pieces TEXT DEFAULT '[]',
            duration_minutes INTEGER DEFAULT 0,
            notes TEXT,
            is_linked_to_habit INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS manga_plans (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            author TEXT,
            start_date TEXT,
            target_end_date TEXT,
            is_active INTEGER DEFAULT 1,
            daily_target_volumes INTEGER DEFAULT 1,
            linked_habit_id TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS manga_volumes (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            plan_id TEXT NOT NULL,
            volume_number INTEGER DEFAULT 1,
            title TEXT,
            is_completed INTEGER DEFAULT 0,
            completed_date TEXT,
            order_idx INTEGER DEFAULT 0,
            notes TEXT,
            total_episodes INTEGER DEFAULT 0,
            completed_episodes INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS manga_logs (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            plan_id TEXT NOT NULL,
            date TEXT,
            volume_numbers TEXT DEFAULT '[]',
            notes TEXT,
            duration_minutes INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS bucket_list (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            title TEXT NOT NULL,
            details TEXT DEFAULT '',
            is_completed INTEGER DEFAULT 0,
            target_date TEXT,
            completed_at TEXT,
            priority INTEGER DEFAULT 1,
            category TEXT DEFAULT 'other',
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS liquid_contexts (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            color_hex TEXT DEFAULT '#45B7D1',
            order_idx INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS liquid_entries (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            date TEXT,
            context_id TEXT NOT NULL,
            mood_raw_value TEXT DEFAULT 'neutral',
            energy INTEGER DEFAULT 5,
            notes TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS secret_zone_entries (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            date TEXT,
            title TEXT,
            content TEXT,
            mood_raw_value TEXT DEFAULT 'neutral',
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS secret_zone_notes (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            entry_id TEXT NOT NULL,
            content TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS workout_records (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            date TEXT,
            type_raw_value TEXT,
            duration_minutes INTEGER DEFAULT 0,
            calories REAL DEFAULT 0,
            notes TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS daily_reflections (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            date TEXT,
            wins TEXT DEFAULT '[]',
            improvements TEXT DEFAULT '[]',
            gratitude TEXT DEFAULT '[]',
            tomorrows_goal TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS scholarship_todos (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            title TEXT NOT NULL,
            deadline TEXT,
            status_raw_value TEXT DEFAULT 'planning',
            amount REAL,
            url TEXT,
            notes TEXT,
            is_completed INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        )`,
        `CREATE TABLE IF NOT EXISTS sync_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            source TEXT,
            device_id TEXT,
            synced_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )`
    ];

    tables.forEach(sql => db.run(sql));
}

// Helpers
function getOrCreateUser(userId, callback) {
    db.get('SELECT * FROM users WHERE id = ?', [userId], (err, row) => {
        if (err) return callback(err);
        if (row) return callback(null, row);
        db.run(
            'INSERT INTO users (id, name, emoji, tagline, xp) VALUES (?, ?, ?, ?, ?)',
            [userId, 'User', '👤', '', 0],
            function(err) {
                if (err) return callback(err);
                callback(null, { id: userId, name: 'User', emoji: '👤', tagline: '', xp: 0 });
            }
        );
    });
}

function runSQL(sql, params = []) {
    return new Promise((resolve, reject) => {
        db.run(sql, params, function(err) {
            if (err) reject(err);
            else resolve({ lastID: this.lastID, changes: this.changes });
        });
    });
}

function getSQL(sql, params = []) {
    return new Promise((resolve, reject) => {
        db.get(sql, params, (err, row) => {
            if (err) reject(err);
            else resolve(row);
        });
    });
}

function allSQL(sql, params = []) {
    return new Promise((resolve, reject) => {
        db.all(sql, params, (err, rows) => {
            if (err) reject(err);
            else resolve(rows);
        });
    });
}

function parseUpdatedAt(val) {
    if (!val) return 0;
    const d = new Date(val);
    return isNaN(d.getTime()) ? 0 : d.getTime();
}

// Generic merge: if client item has newer updated_at, overwrite; else insert if missing.
async function mergeItems(userId, items, table, columns, idColumn = 'id') {
    if (!Array.isArray(items)) return 0;
    let count = 0;
    for (const item of items) {
        if (!item[idColumn]) continue;
        const existing = await getSQL(`SELECT * FROM ${table} WHERE id = ? AND user_id = ?`, [item[idColumn], userId]);
        const clientTime = parseUpdatedAt(item.updated_at || item.updatedAt || item.exportedAt);
        const serverTime = parseUpdatedAt(existing?.updated_at);
        const forceOverwrite = clientTime === 0; // v1 clients without per-item timestamps
        if (!existing) {
            const placeholders = columns.map(() => '?').join(',');
            const values = columns.map(c => {
                const v = item[c] ?? item[c.replace(/_/g, '')] ?? null;
                if (v === undefined || v === null) return null;
                if (typeof v === 'object') return JSON.stringify(v);
                return v;
            });
            await runSQL(
                `INSERT INTO ${table} (id, user_id, ${columns.join(',')}, updated_at) VALUES (?, ?, ${placeholders}, CURRENT_TIMESTAMP)`,
                [item[idColumn], userId, ...values]
            );
            count++;
        } else if (forceOverwrite || clientTime >= serverTime) {
            const sets = columns.map(c => `${c} = ?`).join(',');
            const values = columns.map(c => {
                const v = item[c] ?? item[c.replace(/_/g, '')] ?? null;
                if (v === undefined || v === null) return null;
                if (typeof v === 'object') return JSON.stringify(v);
                return v;
            });
            await runSQL(
                `UPDATE ${table} SET ${sets}, updated_at = CURRENT_TIMESTAMP WHERE id = ?`,
                [...values, item[idColumn]]
            );
            count++;
        }
    }
    return count;
}

// === API ROUTES ===

app.get('/', (req, res) => {
    res.json({ status: 'ok', service: 'HabitTracker Sync API', version: '2.0.0' });
});

// GET /sync/:userId - Pull all data for user
app.get('/sync/:userId', async (req, res) => {
    try {
        const userId = req.params.userId;
        const user = await getSQL('SELECT * FROM users WHERE id = ?', [userId]);
        const habits = await allSQL('SELECT * FROM habits WHERE user_id = ?', [userId]);
        const records = await allSQL('SELECT * FROM habit_records WHERE user_id = ?', [userId]);
        const todos = await allSQL('SELECT * FROM todos WHERE user_id = ?', [userId]);
        const diary = await allSQL('SELECT * FROM diary_entries WHERE user_id = ?', [userId]);
        const runSessions = await allSQL('SELECT * FROM run_sessions WHERE user_id = ?', [userId]);
        const runPlans = await allSQL('SELECT * FROM run_plans WHERE user_id = ?', [userId]);
        const pianoPlans = await allSQL('SELECT * FROM piano_plans WHERE user_id = ?', [userId]);
        const pianoPieces = await allSQL('SELECT * FROM piano_pieces WHERE user_id = ?', [userId]);
        const pianoExercises = await allSQL('SELECT * FROM piano_exercises WHERE user_id = ?', [userId]);
        const pianoSteps = await allSQL('SELECT * FROM piano_steps WHERE user_id = ?', [userId]);
        const pianoLogs = await allSQL('SELECT * FROM piano_logs WHERE user_id = ?', [userId]);
        const mangaPlans = await allSQL('SELECT * FROM manga_plans WHERE user_id = ?', [userId]);
        const mangaVolumes = await allSQL('SELECT * FROM manga_volumes WHERE user_id = ?', [userId]);
        const mangaLogs = await allSQL('SELECT * FROM manga_logs WHERE user_id = ?', [userId]);
        const bucketList = await allSQL('SELECT * FROM bucket_list WHERE user_id = ?', [userId]);
        const liquidContexts = await allSQL('SELECT * FROM liquid_contexts WHERE user_id = ?', [userId]);
        const liquidEntries = await allSQL('SELECT * FROM liquid_entries WHERE user_id = ?', [userId]);
        const secretZoneEntries = await allSQL('SELECT * FROM secret_zone_entries WHERE user_id = ?', [userId]);
        const secretZoneNotes = await allSQL('SELECT * FROM secret_zone_notes WHERE user_id = ?', [userId]);
        const workoutRecords = await allSQL('SELECT * FROM workout_records WHERE user_id = ?', [userId]);
        const dailyReflections = await allSQL('SELECT * FROM daily_reflections WHERE user_id = ?', [userId]);
        const scholarshipTodos = await allSQL('SELECT * FROM scholarship_todos WHERE user_id = ?', [userId]);

        const payload = {
            version: 2,
            exportedAt: new Date().toISOString(),
            source: 'server',
            habits: habits.map(h => ({
                id: h.id, name: h.name, emoji: h.emoji, category: h.category,
                targetDays: JSON.parse(h.target_days || '[0,1,2,3,4,5,6]'), color: h.color,
                updated_at: h.updated_at
            })),
            records: records.map(r => ({
                id: r.id, habitId: r.habit_id, date: r.date, completed: !!r.completed,
                updated_at: r.updated_at
            })),
            todos: todos.map(t => ({
                id: t.id, title: t.title, isCompleted: !!t.is_completed,
                priority: t.priority, category: t.category, dueDate: t.due_date,
                updated_at: t.updated_at
            })),
            diary: diary.map(d => ({
                id: d.id, date: d.date, body: d.content,
                moods: JSON.parse(d.moods || '[]'), tags: JSON.parse(d.tags || '[]'),
                updated_at: d.updated_at
            })),
            profile: user ? { name: user.name, emoji: user.emoji, tagline: user.tagline || '', xp: user.xp || 0 } : { name: 'User', emoji: '👤', tagline: '', xp: 0 },
            runSessions: runSessions.map(x => ({ ...x, routeData: x.route_data, splitsData: x.splits_data, updated_at: x.updated_at })),
            runPlans: runPlans.map(x => ({ ...x, scheduleJSON: x.schedule_json, updated_at: x.updated_at })),
            pianoPlans: pianoPlans.map(x => ({ ...x, linkedHabitId: x.linked_habit_id, updated_at: x.updated_at })),
            pianoPieces: pianoPieces.map(x => ({ ...x, planId: x.plan_id, order: x.order_idx, updated_at: x.updated_at })),
            pianoExercises: pianoExercises.map(x => ({ ...x, planId: x.plan_id, categoryRawValue: x.category_raw_value, durationMinutes: x.duration_minutes, frequencyPerWeek: x.frequency_per_week, order: x.order_idx, updated_at: x.updated_at })),
            pianoSteps: pianoSteps.map(x => ({ ...x, planId: x.plan_id, descriptionText: x.description_text, order: x.order_idx, updated_at: x.updated_at })),
            pianoLogs: pianoLogs.map(x => ({ ...x, exercisedItems: JSON.parse(x.exercised_items || '[]'), practicedPieces: JSON.parse(x.practiced_pieces || '[]'), durationMinutes: x.duration_minutes, isLinkedToHabit: !!x.is_linked_to_habit, updated_at: x.updated_at })),
            mangaPlans: mangaPlans.map(x => ({ ...x, startDate: x.start_date, targetEndDate: x.target_end_date, dailyTargetVolumes: x.daily_target_volumes, linkedHabitId: x.linked_habit_id, updated_at: x.updated_at })),
            mangaVolumes: mangaVolumes.map(x => ({ ...x, planId: x.plan_id, volumeNumber: x.volume_number, isCompleted: !!x.is_completed, completedDate: x.completed_date, order: x.order_idx, totalEpisodes: x.total_episodes, completedEpisodes: x.completed_episodes, updated_at: x.updated_at })),
            mangaLogs: mangaLogs.map(x => ({ ...x, planId: x.plan_id, volumeNumbers: JSON.parse(x.volume_numbers || '[]'), durationMinutes: x.duration_minutes, updated_at: x.updated_at })),
            bucketList: bucketList.map(x => ({ ...x, isCompleted: !!x.is_completed, targetDate: x.target_date, completedAt: x.completed_at, updated_at: x.updated_at })),
            liquidContexts: liquidContexts.map(x => ({ ...x, colorHex: x.color_hex, order: x.order_idx, updated_at: x.updated_at })),
            liquidEntries: liquidEntries.map(x => ({ ...x, contextId: x.context_id, moodRawValue: x.mood_raw_value, updated_at: x.updated_at })),
            secretZoneEntries: secretZoneEntries.map(x => ({ ...x, moodRawValue: x.mood_raw_value, updated_at: x.updated_at })),
            secretZoneNotes: secretZoneNotes.map(x => ({ ...x, entryId: x.entry_id, updated_at: x.updated_at })),
            workoutRecords: workoutRecords.map(x => ({ ...x, typeRawValue: x.type_raw_value, durationMinutes: x.duration_minutes, updated_at: x.updated_at })),
            dailyReflections: dailyReflections.map(x => ({ ...x, wins: JSON.parse(x.wins || '[]'), improvements: JSON.parse(x.improvements || '[]'), gratitude: JSON.parse(x.gratitude || '[]'), tomorrowsGoal: x.tomorrows_goal, updated_at: x.updated_at })),
            scholarshipTodos: scholarshipTodos.map(x => ({ ...x, statusRawValue: x.status_raw_value, isCompleted: !!x.is_completed, updated_at: x.updated_at }))
        };

        res.json(payload);
    } catch (error) {
        console.error('Sync pull error:', error);
        res.status(500).json({ error: 'Sync failed', details: error.message });
    }
});

// POST /sync/:userId - Push (merge) data from client
app.post('/sync/:userId', async (req, res) => {
    try {
        const userId = req.params.userId;
        const data = req.body;
        const deviceId = req.headers['x-device-id'] || 'unknown';
        const source = req.headers['x-source'] || data.source || 'unknown';

        if (!data || !data.version) {
            return res.status(400).json({ error: 'Invalid payload' });
        }

        await new Promise((resolve, reject) => {
            getOrCreateUser(userId, (err) => {
                if (err) reject(err);
                else resolve();
            });
        });

        // Profile merge
        if (data.profile) {
            const existing = await getSQL('SELECT * FROM users WHERE id = ?', [userId]);
            const clientTime = parseUpdatedAt(data.exportedAt);
            const serverTime = parseUpdatedAt(existing?.updated_at);
            if (!existing || clientTime >= serverTime) {
                const newName = data.profile.name || existing?.name || 'User';
                const newEmoji = data.profile.emoji || existing?.emoji || '👤';
                const newTagline = data.profile.tagline || existing?.tagline || '';
                const newXp = Math.max(data.profile.xp || 0, existing?.xp || 0);
                if (existing) {
                    await runSQL('UPDATE users SET name = ?, emoji = ?, tagline = ?, xp = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?', [newName, newEmoji, newTagline, newXp, userId]);
                } else {
                    await runSQL('INSERT INTO users (id, name, emoji, tagline, xp) VALUES (?, ?, ?, ?, ?)', [userId, newName, newEmoji, newTagline, newXp]);
                }
            }
        }

        // Core models
        await mergeItems(userId, data.habits, 'habits', ['name', 'emoji', 'category', 'target_days', 'color']);
        await mergeItems(userId, data.records, 'habit_records', ['habit_id', 'date', 'completed']);
        await mergeItems(userId, data.todos, 'todos', ['title', 'is_completed', 'priority', 'category', 'due_date', 'completed_at']);
        await mergeItems(userId, data.diary, 'diary_entries', ['date', 'content', 'moods', 'tags']);

        // Extended models
        await mergeItems(userId, data.runSessions, 'run_sessions', ['start_date', 'end_date', 'duration', 'total_distance', 'elevation_gain', 'elevation_loss', 'calories', 'avg_heart_rate', 'max_heart_rate', 'steps', 'notes', 'weather', 'activity_type_raw', 'route_data', 'splits_data']);
        await mergeItems(userId, data.runPlans, 'run_plans', ['name', 'target_distance_meters', 'target_duration_seconds', 'baseline_distance_meters', 'baseline_duration_seconds', 'start_date', 'end_date', 'schedule_json', 'is_active', 'is_completed', 'current_week']);
        await mergeItems(userId, data.pianoPlans, 'piano_plans', ['name', 'is_active', 'linked_habit_id']);
        await mergeItems(userId, data.pianoPieces, 'piano_pieces', ['plan_id', 'title', 'composer', 'difficulty', 'is_completed', 'order_idx', 'notes', 'target_date']);
        await mergeItems(userId, data.pianoExercises, 'piano_exercises', ['plan_id', 'name', 'category_raw_value', 'duration_minutes', 'frequency_per_week', 'is_active', 'order_idx', 'notes']);
        await mergeItems(userId, data.pianoSteps, 'piano_steps', ['plan_id', 'title', 'description_text', 'is_completed', 'order_idx', 'target_date', 'completed_date']);
        await mergeItems(userId, data.pianoLogs, 'piano_logs', ['date', 'exercised_items', 'practiced_pieces', 'duration_minutes', 'notes', 'is_linked_to_habit']);
        await mergeItems(userId, data.mangaPlans, 'manga_plans', ['name', 'author', 'start_date', 'target_end_date', 'is_active', 'daily_target_volumes', 'linked_habit_id']);
        await mergeItems(userId, data.mangaVolumes, 'manga_volumes', ['plan_id', 'volume_number', 'title', 'is_completed', 'completed_date', 'order_idx', 'notes', 'total_episodes', 'completed_episodes']);
        await mergeItems(userId, data.mangaLogs, 'manga_logs', ['plan_id', 'date', 'volume_numbers', 'notes', 'duration_minutes']);
        await mergeItems(userId, data.bucketList, 'bucket_list', ['title', 'details', 'is_completed', 'target_date', 'completed_at', 'priority', 'category']);
        await mergeItems(userId, data.liquidContexts, 'liquid_contexts', ['name', 'color_hex', 'order_idx']);
        await mergeItems(userId, data.liquidEntries, 'liquid_entries', ['date', 'context_id', 'mood_raw_value', 'energy', 'notes']);
        await mergeItems(userId, data.secretZoneEntries, 'secret_zone_entries', ['date', 'title', 'content', 'mood_raw_value']);
        await mergeItems(userId, data.secretZoneNotes, 'secret_zone_notes', ['entry_id', 'content']);
        await mergeItems(userId, data.workoutRecords, 'workout_records', ['date', 'type_raw_value', 'duration_minutes', 'calories', 'notes']);
        await mergeItems(userId, data.dailyReflections, 'daily_reflections', ['date', 'wins', 'improvements', 'gratitude', 'tomorrows_goal']);
        await mergeItems(userId, data.scholarshipTodos, 'scholarship_todos', ['title', 'deadline', 'status_raw_value', 'amount', 'url', 'notes', 'is_completed']);

        await runSQL('INSERT INTO sync_log (user_id, source, device_id) VALUES (?, ?, ?)', [userId, source, deviceId]);

        const counts = {
            habits: (await allSQL('SELECT COUNT(*) as c FROM habits WHERE user_id = ?', [userId]))[0].c,
            records: (await allSQL('SELECT COUNT(*) as c FROM habit_records WHERE user_id = ?', [userId]))[0].c,
            todos: (await allSQL('SELECT COUNT(*) as c FROM todos WHERE user_id = ?', [userId]))[0].c,
            diary: (await allSQL('SELECT COUNT(*) as c FROM diary_entries WHERE user_id = ?', [userId]))[0].c,
            runSessions: (await allSQL('SELECT COUNT(*) as c FROM run_sessions WHERE user_id = ?', [userId]))[0].c,
            runPlans: (await allSQL('SELECT COUNT(*) as c FROM run_plans WHERE user_id = ?', [userId]))[0].c,
            pianoPlans: (await allSQL('SELECT COUNT(*) as c FROM piano_plans WHERE user_id = ?', [userId]))[0].c,
            mangaPlans: (await allSQL('SELECT COUNT(*) as c FROM manga_plans WHERE user_id = ?', [userId]))[0].c,
            bucketList: (await allSQL('SELECT COUNT(*) as c FROM bucket_list WHERE user_id = ?', [userId]))[0].c,
            workoutRecords: (await allSQL('SELECT COUNT(*) as c FROM workout_records WHERE user_id = ?', [userId]))[0].c,
            scholarshipTodos: (await allSQL('SELECT COUNT(*) as c FROM scholarship_todos WHERE user_id = ?', [userId]))[0].c,
        };

        res.json({ success: true, merged: true, serverTime: new Date().toISOString(), counts });
    } catch (error) {
        console.error('Sync push error:', error);
        res.status(500).json({ error: 'Sync failed', details: error.message });
    }
});

// GET /sync/:userId/status
app.get('/sync/:userId/status', async (req, res) => {
    try {
        const userId = req.params.userId;
        const lastSync = await getSQL('SELECT * FROM sync_log WHERE user_id = ? ORDER BY synced_at DESC LIMIT 1', [userId]);
        const counts = await getSQL(`
            SELECT 
                (SELECT COUNT(*) FROM habits WHERE user_id = ?) as habit_count,
                (SELECT COUNT(*) FROM habit_records WHERE user_id = ?) as record_count,
                (SELECT COUNT(*) FROM todos WHERE user_id = ?) as todo_count,
                (SELECT COUNT(*) FROM diary_entries WHERE user_id = ?) as diary_count,
                (SELECT COUNT(*) FROM run_sessions WHERE user_id = ?) as run_session_count,
                (SELECT COUNT(*) FROM run_plans WHERE user_id = ?) as run_plan_count,
                (SELECT COUNT(*) FROM piano_plans WHERE user_id = ?) as piano_plan_count,
                (SELECT COUNT(*) FROM manga_plans WHERE user_id = ?) as manga_plan_count,
                (SELECT COUNT(*) FROM bucket_list WHERE user_id = ?) as bucket_count,
                (SELECT COUNT(*) FROM workout_records WHERE user_id = ?) as workout_count,
                (SELECT COUNT(*) FROM scholarship_todos WHERE user_id = ?) as scholarship_count
        `, [userId, userId, userId, userId, userId, userId, userId, userId, userId, userId, userId]);

        res.json({ userId, lastSync: lastSync ? lastSync.synced_at : null, source: lastSync ? lastSync.source : null, counts });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Error handling
app.use((err, req, res, next) => {
    console.error('Unhandled error:', err);
    res.status(500).json({ error: 'Internal server error' });
});

// Start server
app.listen(PORT, () => {
    console.log(`HabitTracker Sync API running on port ${PORT}`);
    console.log(`Database: ${dbPath}`);
});

// Graceful shutdown
process.on('SIGINT', () => {
    db.close((err) => {
        if (err) console.error('DB close error:', err);
        console.log('Database connection closed');
        process.exit(0);
    });
});
