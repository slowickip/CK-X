#!/usr/bin/env python3
"""CK-X host agent.

Runs on the Mac (outside Docker) so the jumphost container can ask for the
Multipass VMs to be rolled back to the clean snapshot when an exam starts.

  GET  /health  -> 200 "ok"
  POST /reset   -> runs `./ckx reset`, 200 on success, 500 with log tail on failure

Listens on 127.0.0.1 only; Docker Desktop forwards host.docker.internal there.
Every request must carry the token from cluster/state/agent-token in the
X-CKX-Token header.
"""
import http.server
import os
import subprocess
import sys
import threading

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOKEN_FILE = os.path.join(ROOT, "cluster", "state", "agent-token")
CKX = os.path.join(ROOT, "ckx")
PORT = int(os.environ.get("CKX_AGENT_PORT", "9999"))

# Concurrent /reset requests share one restore instead of queueing a second one,
# which would wipe the lab that the first caller has set up in the meantime.
reset_cond = threading.Condition()
reset_state = {"running": False, "generation": 0, "result": (0, "")}


def run_reset():
    with reset_cond:
        if reset_state["running"]:
            gen = reset_state["generation"]
            reset_cond.wait_for(lambda: reset_state["generation"] != gen)
            return reset_state["result"]
        reset_state["running"] = True
    try:
        proc = subprocess.run([CKX, "reset"], cwd=ROOT, capture_output=True, text=True)
        result = (proc.returncode, (proc.stdout + proc.stderr)[-4000:])
    except Exception as exc:  # keep the agent alive whatever happens
        result = (1, f"reset failed: {exc}\n")
    with reset_cond:
        reset_state.update(running=False, result=result, generation=reset_state["generation"] + 1)
        reset_cond.notify_all()
    return result


def load_token():
    with open(TOKEN_FILE) as f:
        return f.read().strip()


class Handler(http.server.BaseHTTPRequestHandler):
    def _reply(self, code, body):
        data = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _authorised(self):
        return self.headers.get("X-CKX-Token", "") == load_token()

    def do_GET(self):
        if self.path == "/health":
            return self._reply(200, "ok\n")
        self._reply(404, "not found\n")

    def do_POST(self):
        if self.path != "/reset":
            return self._reply(404, "not found\n")
        if not self._authorised():
            return self._reply(403, "bad token\n")
        code, out = run_reset()
        sys.stderr.write(out)
        self._reply(200 if code == 0 else 500, out)

    def log_message(self, fmt, *args):
        sys.stderr.write("[ckx-agent] " + (fmt % args) + "\n")


if __name__ == "__main__":
    server = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    sys.stderr.write(f"[ckx-agent] listening on 127.0.0.1:{PORT}\n")
    server.serve_forever()
