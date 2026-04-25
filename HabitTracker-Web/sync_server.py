#!/usr/bin/env python3
"""Local WiFi sync relay for HabitTracker. Run: python3 sync_server.py"""
import json, os, threading
from http.server import HTTPServer, BaseHTTPRequestHandler

DATA_FILE = os.path.join(os.path.dirname(__file__), "sync_data.json")
_lock = threading.Lock()

import re

def _load_all():
    try:
        with open(DATA_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {}

def _load(user_id="default"):
    store = _load_all()
    return store.get(user_id, {"version": 1, "habits": [], "records": [], "todos": [], "diary": [], "profile": {}})

def _merge_list(old, new, key="id"):
    if not new:
        return old or []
    if not old:
        return new or []
    merged = {item.get(key, str(i)): item for i, item in enumerate(old)}
    for item in new:
        k = item.get(key, str(len(merged)))
        if k in merged:
            existing = merged[k]
            if _has_content(item) and not _has_content(existing):
                merged[k] = item
            elif _has_content(existing) and _has_content(item):
                if _is_newer(item, existing):
                    merged[k] = item
        else:
            merged[k] = item
    return list(merged.values())

def _has_content(item):
    if not item:
        return False
    if isinstance(item, dict):
        return any(v for k, v in item.items() if k not in ("id", "version") and v not in (None, "", [], {}))
    return True

def _is_newer(a, b):
    ta = a.get("exportedAt") or a.get("updatedAt") or ""
    tb = b.get("exportedAt") or b.get("updatedAt") or ""
    return ta > tb

def _merge_payload(old, new):
    result = dict(old)
    for key in ["habits", "records", "todos", "diary"]:
        old_list = old.get(key) or []
        new_list = new.get(key) or []
        if new_list and not old_list:
            result[key] = new_list
        elif old_list and not new_list:
            result[key] = old_list
        else:
            result[key] = _merge_list(old_list, new_list)
    old_prof = old.get("profile") or {}
    new_prof = new.get("profile") or {}
    if _has_content(new_prof) and not _has_content(old_prof):
        result["profile"] = new_prof
    elif _has_content(old_prof) and _has_content(new_prof):
        result["profile"] = new_prof if _is_newer(new_prof, old_prof) else old_prof
    else:
        result["profile"] = old_prof or new_prof
    result["version"] = max(old.get("version", 1), new.get("version", 1))
    result["exportedAt"] = new.get("exportedAt") or old.get("exportedAt")
    result["source"] = new.get("source") or old.get("source")
    return result

def _save(data, user_id="default"):
    with _lock:
        store = _load_all()
        existing = store.get(user_id, {"version": 1, "habits": [], "records": [], "todos": [], "diary": [], "profile": {}})
        merged = _merge_payload(existing, data)
        store[user_id] = merged
        with open(DATA_FILE, "w", encoding="utf-8") as f:
            json.dump(store, f, ensure_ascii=False, indent=2)

class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args): pass

    def _send_json(self, status, data):
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.end_headers()
        self.wfile.write(json.dumps(data, ensure_ascii=False).encode("utf-8"))

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Device-ID, X-Source")
        self.end_headers()

    def do_GET(self):
        path = self.path

        # Health check
        if path == "/" or path == "":
            self._send_json(200, {"status": "ok", "service": "HabitTracker Sync API", "version": "1.0.0"})
            return

        # Match /sync/:userId/status or /sync/:userId
        m = re.match(r"^/sync/([^/]+)(?:/(.+))?", path)
        if m:
            user_id = m.group(1)
            endpoint = m.group(2)

            if endpoint == "status":
                store = _load_all()
                user_data = store.get(user_id, {})
                habits = user_data.get("habits", [])
                records = user_data.get("records", [])
                todos = user_data.get("todos", [])
                diary = user_data.get("diary", [])
                self._send_json(200, {
                    "userId": user_id,
                    "counts": {
                        "habit_count": len(habits),
                        "record_count": len(records),
                        "todo_count": len(todos),
                        "diary_count": len(diary)
                    }
                })
                return
            else:
                data = _load(user_id)
                self._send_json(200, data)
                return

        self._send_json(404, {"error": "Not found"})

    def do_POST(self):
        path = self.path

        m = re.match(r"^/sync/([^/]+)", path)
        if m:
            user_id = m.group(1)
            length = int(self.headers.get("Content-Length", 0))
            body = self.rfile.read(length)
            try:
                data = json.loads(body.decode("utf-8"))
                _save(data, user_id)
                store = _load_all()
                user_data = store.get(user_id, {})
                self._send_json(200, {
                    "success": True,
                    "merged": True,
                    "counts": {
                        "habits": len(user_data.get("habits", [])),
                        "records": len(user_data.get("records", [])),
                        "todos": len(user_data.get("todos", [])),
                        "diary": len(user_data.get("diary", []))
                    }
                })
                return
            except Exception as e:
                self._send_json(400, {"error": "Bad request", "details": str(e)})
                return

        self._send_json(404, {"error": "Not found"})

if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8766"))
    print(f"Sync server running at http://0.0.0.0:{port}")
    print(f"Endpoints: GET/POST /sync/:userId, GET /sync/:userId/status")
    HTTPServer(("0.0.0.0", port), Handler).serve_forever()
