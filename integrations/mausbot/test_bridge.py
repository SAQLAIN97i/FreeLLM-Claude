import json, os, subprocess, sys, tempfile, threading, time, urllib.request, urllib.error
from pathlib import Path
from http.server import ThreadingHTTPServer
os.environ["MAUSBOT_BRIDGE_TOKEN"]="test-secret"
tmp=tempfile.TemporaryDirectory(); os.environ["MAUSBOT_DB"]=str(Path(tmp.name)/"db.sqlite")
sys.path.insert(0,str(Path(__file__).parent))
# Import starts the server, so execute in a child process.
p=subprocess.Popen([sys.executable,str(Path(__file__).with_name("bridge.py"))],env=os.environ.copy())
base="http://127.0.0.1:8787"
def req(path,method="GET",data=None,auth=True):
    raw=None if data is None else json.dumps(data).encode()
    h={"Authorization":"Bearer test-secret"} if auth else {}
    if raw is not None: h["Content-Type"]="application/json"
    q=urllib.request.Request(base+path,data=raw,headers=h,method=method)
    try:
        with urllib.request.urlopen(q,timeout=3) as r: return r.status,json.loads(r.read())
    except urllib.error.HTTPError as e: return e.code,json.loads(e.read())
try:
    for _ in range(40):
        try:
            if req("/health")[0]==200: break
        except Exception: time.sleep(.1)
    assert req("/v1/tasks",auth=False)[0]==401
    code,task=req("/v1/tasks","POST",{"agent":"opencode","prompt":"Say hello"})
    assert code==201 and task["status"]=="pending_approval"
    code,detail=req("/v1/tasks/"+task["id"])
    assert code==200 and detail["status"]=="pending_approval"
    code,approved=req("/v1/tasks/"+task["id"]+"/approve","POST",{"approved_by":"test"})
    assert code==200 and approved["approved"]
    code,cancel=req("/v1/tasks/"+task["id"]+"/cancel","POST",{})
    assert code==200 and cancel["cancelled"]
    code,repeated_cancel=req("/v1/tasks/"+task["id"]+"/cancel","POST",{})
    assert code==409 and repeated_cancel["error"]=="task missing or already running/finished"
    print("bridge API tests passed")
finally:
    p.terminate(); p.wait(timeout=5); tmp.cleanup()
