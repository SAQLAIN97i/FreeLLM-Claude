#!/usr/bin/env python3
"""Small authenticated MausBot task bridge. Approval is required before execution."""
import hmac, json, os, sqlite3, threading, time, uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

DB = os.environ.get("MAUSBOT_DB", "/data/tasks.sqlite3")
TOKEN = os.environ.get("MAUSBOT_BRIDGE_TOKEN", "")
MAX_BODY = 64 * 1024
LOCK = threading.Lock()

def db():
    Path(DB).parent.mkdir(parents=True, exist_ok=True)
    c = sqlite3.connect(DB, timeout=15)
    c.row_factory = sqlite3.Row
    c.execute("""CREATE TABLE IF NOT EXISTS tasks(
      id TEXT PRIMARY KEY, agent TEXT NOT NULL, prompt TEXT NOT NULL,
      status TEXT NOT NULL, created REAL NOT NULL, updated REAL NOT NULL,
      approved_by TEXT, result TEXT, error TEXT)""")
    return c

class Handler(BaseHTTPRequestHandler):
    server_version = "MausBotBridge/0.1"
    def send(self, code, obj):
        raw = json.dumps(obj).encode()
        self.send_response(code); self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(raw))); self.send_header("Cache-Control","no-store")
        self.end_headers(); self.wfile.write(raw)
    def authorized(self):
        supplied = self.headers.get("Authorization","")
        return bool(TOKEN) and supplied.startswith("Bearer ") and hmac.compare_digest(supplied[7:], TOKEN)
    def body(self):
        n=int(self.headers.get("Content-Length","0"))
        if n < 1 or n > MAX_BODY: raise ValueError("body must be 1..65536 bytes")
        data=json.loads(self.rfile.read(n))
        if not isinstance(data,dict): raise ValueError("JSON object required")
        return data
    def do_GET(self):
        path=urlparse(self.path).path
        if path=="/health": return self.send(200,{"ok":True,"service":"mausbot-bridge"})
        if not self.authorized(): return self.send(401,{"error":"unauthorized"})
        if path=="/v1/tasks":
            with db() as c: rows=c.execute("SELECT id,agent,status,created,updated,approved_by,result,error FROM tasks ORDER BY created DESC LIMIT 100").fetchall()
            return self.send(200,{"tasks":[dict(x) for x in rows]})
        if path.startswith("/v1/tasks/"):
            tid=path.rsplit("/",1)[-1]
            with db() as c: row=c.execute("SELECT * FROM tasks WHERE id=?",(tid,)).fetchone()
            return self.send(200,dict(row)) if row else self.send(404,{"error":"not_found"})
        return self.send(404,{"error":"not_found"})
    def do_POST(self):
        if not self.authorized(): return self.send(401,{"error":"unauthorized"})
        try: data=self.body()
        except Exception as e: return self.send(400,{"error":str(e)})
        path=urlparse(self.path).path
        if path=="/v1/tasks":
            agent=data.get("agent","opencode"); prompt=data.get("prompt","")
            if agent not in ("opencode","hermes") or not isinstance(prompt,str) or not prompt.strip() or len(prompt)>12000:
                return self.send(400,{"error":"agent must be opencode/hermes and prompt 1..12000 chars"})
            tid=str(uuid.uuid4()); now=time.time()
            with db() as c: c.execute("INSERT INTO tasks VALUES(?,?,?,?,?,?,?,?,?)",(tid,agent,prompt,"pending_approval",now,now,None,None,None))
            return self.send(201,{"id":tid,"status":"pending_approval","message":"Task stored. Explicit approval required."})
        parts=path.strip("/").split("/")
        if len(parts)==4 and parts[:2]==["v1","tasks"]:
            tid,action=parts[2],parts[3]
            if action=="approve":
                who=data.get("approved_by","operator")
                with db() as c:
                    cur=c.execute("UPDATE tasks SET status='approved',approved_by=?,updated=? WHERE id=? AND status='pending_approval'",(str(who)[:100],time.time(),tid))
                return self.send(200,{"id":tid,"approved":bool(cur.rowcount)}) if cur.rowcount else self.send(409,{"error":"task missing or not awaiting approval"})
            if action=="cancel":
                with db() as c:
                    cur=c.execute("UPDATE tasks SET status='cancelled',updated=? WHERE id=? AND status IN ('pending_approval','approved')",(time.time(),tid))
                return self.send(200,{"id":tid,"cancelled":bool(cur.rowcount)}) if cur.rowcount else self.send(409,{"error":"task missing or already running/finished"})
        return self.send(404,{"error":"not_found"})
    def log_message(self, fmt, *args): pass

if not TOKEN: raise SystemExit("MAUSBOT_BRIDGE_TOKEN is required; refusing unauthenticated startup")
with db(): pass
server=ThreadingHTTPServer(("0.0.0.0",int(os.environ.get("MAUSBOT_BRIDGE_PORT","8787"))),Handler)
server.serve_forever()
