"""Roblox Studio MCP client wrapper for Candle Animations automation."""
import json
import subprocess
import sys

MCP_BINARY = "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"

class StudioClient:
    def __init__(self):
        self.proc = subprocess.Popen(
            [MCP_BINARY],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True
        )
        self._msg_id = 0
        self._init()
        self.studio_id = None
        self._find_studio()

    def _next_id(self):
        self._msg_id += 1
        return self._msg_id

    def _send(self, payload):
        self.proc.stdin.write(json.dumps(payload) + "\n")
        self.proc.stdin.flush()

    def _recv(self):
        line = self.proc.stdout.readline()
        if not line:
            return None
        return json.loads(line)

    def _init(self):
        self._send({
            "jsonrpc": "2.0",
            "id": self._next_id(),
            "method": "initialize",
            "params": {
                "protocolVersion": "2024-11-05",
                "capabilities": {},
                "clientInfo": {"name": "candle-agent", "version": "1.0"}
            }
        })
        self._recv()
        self._send({"jsonrpc": "2.0", "method": "notifications/initialized"})

    def _find_studio(self):
        res = self.call("list_roblox_studios", {})
        try:
            content = res.get("content", [])
            for c in content:
                if c.get("type") == "text":
                    data = json.loads(c.get("text", "{}"))
                    studios = data.get("studios", [])
                    if studios:
                        self.studio_id = studios[0]["id"]
                        return
        except Exception as e:
            print("Error finding studio:", e, file=sys.stderr)

    def call(self, tool_name, args):
        payload = {
            "jsonrpc": "2.0",
            "id": self._next_id(),
            "method": "tools/call",
            "params": {
                "name": tool_name,
                "arguments": args
            }
        }
        self._send(payload)
        res = self._recv()
        if not res:
            return None
        if "error" in res:
            raise RuntimeError(f"MCP Error: {res['error']}")
        return res.get("result", {})

    def luau(self, code, datamodel="Edit"):
        if not self.studio_id:
            self._find_studio()
        args = {
            "code": code,
            "datamodel_type": datamodel,
            "studio_id": self.studio_id
        }
        res = self.call("execute_luau", args)
        out = []
        for c in res.get("content", []):
            if c.get("type") == "text":
                out.append(c.get("text", ""))
        return "\n".join(out)

    def close(self):
        try:
            self.proc.terminate()
        except Exception:
            pass

if __name__ == "__main__":
    client = StudioClient()
    if len(sys.argv) > 1:
        cmd = sys.argv[1]
        if cmd == "luau":
            code = sys.argv[2] if len(sys.argv) > 2 else sys.stdin.read()
            print(client.luau(code))
        elif cmd == "studios":
            print(json.dumps(client.call("list_roblox_studios", {}), indent=2))
    else:
        print("Studio ID:", client.studio_id)
    client.close()
