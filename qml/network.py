#!/usr/bin/env python3
"""The network behind the Network sheet (NetworkPage.qml).

  network.py watch             one JSON object a second while the sheet is open:
                               the link, its traffic, the answers of the router
                               and of the internet. The end of stdin stops it.
  network.py dns <id>          uses these servers on the active connection, or
                               "before" for the ones it had. Puts the old ones
                               back when names stop resolving.
  network.py reconnect         takes the active connection down and up again.

The last two print {"ok": bool, "error": str}. Everything goes through
NetworkManager as the user, one connection at a time; no system file is touched.
"""
import collections
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import threading
import time

STATE = os.path.join(os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"),
                     "ryoku", "miyabi")
BEFORE = os.path.join(STATE, "dns-before.json")
INTERNET = "1.1.1.1"    # answers ping from nearly everywhere
WINDOW = 30             # seconds of answers the figures speak for
DETAILS_EVERY = 5
ENV = dict(os.environ, LC_ALL="C.UTF-8")
PRESETS = {
    "opendns": ("dns.opendns.com", ["208.67.222.222", "208.67.220.220"], ["2620:119:35::35", "2620:119:53::53"]),
    "quad9": ("dns.quad9.net", ["9.9.9.9", "149.112.112.112"], ["2620:fe::fe", "2620:fe::9"]),
    "cloudflare": ("one.one.one.one", ["1.1.1.1", "1.0.0.1"], ["2606:4700:4700::1111", "2606:4700:4700::1001"]),
    "google": ("dns.google", ["8.8.8.8", "8.8.4.4"], ["2001:4860:4860::8888", "2001:4860:4860::8844"]),
}
FIELDS = ["ipv4.dns", "ipv4.ignore-auto-dns", "ipv6.dns", "ipv6.ignore-auto-dns", "connection.dns-over-tls"]


def run(*args, timeout=10):
    try:
        done = subprocess.run(args, capture_output=True, text=True, env=ENV, timeout=timeout)
    except (OSError, subprocess.TimeoutExpired) as e:
        return 1, "", str(e)
    return done.returncode, done.stdout.strip(), done.stderr.strip()


def read(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return ""


def parse_route(text):
    """The device, own address and router of `ip -j route get`, or None."""
    try:
        r = json.loads(text)[0]
        return {"dev": r["dev"], "ip": r.get("prefsrc", ""), "gateway": r.get("gateway", "")}
    except (ValueError, LookupError, TypeError):
        return None


def parse_ping(line):
    """(sequence, milliseconds or None when lost) of a line of `ping -O`, or None."""
    m = re.search(r"icmp_seq=(\d+)", line)
    if not m:
        return None
    t = re.search(r"time[=<]([\d.]+)", line)
    if t:
        return int(m[1]), float(t[1])
    return (int(m[1]), None) if "no answer" in line or "nreachable" in line else None


def summary(answers):
    """Median delay, jitter (mean change between answers) and packets lost."""
    good = [a for a in answers if a is not None]
    steps = [abs(b - a) for a, b in zip(good, good[1:])]
    return {"n": len(answers), "lost": len(answers) - len(good),
            "ms": round(sorted(good)[len(good) // 2], 1) if good else None,
            "jitter": round(sum(steps) / len(steps), 1) if steps else None}


def servers(value):
    """Plain addresses of an nmcli DNS list ("ip#name,ip#name")."""
    return [s.split("#")[0] for s in re.split(r"[,;\s|]+", value or "") if s]


def dns_id(props):
    """Which choice a connection's settings are: a preset, "auto" or "custom"."""
    own = servers(props.get("ipv4.dns")) + servers(props.get("ipv6.dns"))
    if not own:
        return "auto"
    if props.get("ipv4.ignore-auto-dns") == "yes":
        for key, (_, v4, v6) in PRESETS.items():
            if set(own) <= set(v4 + v6):
                return key
    return "custom"


def properties(uuid, fields):
    # one field a line, in the order asked for
    code, out, _ = run("nmcli", "-e", "no", "-t", "-f", ",".join(fields), "connection", "show", uuid)
    got = dict(line.split(":", 1) for line in out.splitlines() if ":" in line) if code == 0 else {}
    return {f: got[f] for f in fields if f in got}


def tls_number(value):
    """nmcli prints "2 (yes)" in some modes; it takes the bare number back."""
    m = re.match(r"-?\d+", value or "")
    return m[0] if m else {"yes": "2", "opportunistic": "1", "no": "0"}.get(value, "-1")


def link():
    route = parse_route(run("ip", "-j", "route", "get", INTERNET)[1])
    if not route:
        return None
    dev = route["dev"]
    _, out, _ = run("nmcli", "-e", "no", "-t", "-f", "UUID,TYPE,DEVICE", "connection", "show", "--active")
    route.update(uuid="", type="")
    for line in out.splitlines():
        part = line.split(":")
        if len(part) >= 3 and part[2] == dev:
            route.update(uuid=part[0], type=part[1])
    speed = read(f"/sys/class/net/{dev}/speed")
    route["speed"] = int(speed) if re.fullmatch(r"[1-9]\d*", speed) else 0
    return route


def before():
    try:
        with open(BEFORE) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def details():
    now = link()
    if not now:
        return {"online": False}
    now["online"] = True
    # A tunnel brings its own DNS; only real networks are changed here.
    now["ours"] = bool(now["uuid"]) and now["type"] in ("802-3-ethernet", "802-11-wireless")
    if now["ours"]:
        props = properties(now["uuid"], FIELDS)
        now["dns"] = dns_id(props)
        now["secure"] = tls_number(props.get("connection.dns-over-tls")) == "2"
        old = before().get(now["uuid"])
        # The old servers are offered only when no preset stands for them.
        was = dns_id(old) if old else ""
        now["before"] = was if was in ("auto", "custom") and old != props else ""
    return now


class Pinger:
    def __init__(self, host):
        self.host, self.answers = host, collections.OrderedDict()
        self.lock = threading.Lock()
        self.process = subprocess.Popen(["ping", "-n", "-O", "-W", "1", "-i", "1", host], env=ENV, text=True,
                                        stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        threading.Thread(target=self.listen, daemon=True).start()

    def listen(self):
        for line in self.process.stdout:
            got = parse_ping(line)
            if got:
                with self.lock:
                    self.answers[got[0]] = got[1]
                    while len(self.answers) > WINDOW:
                        self.answers.popitem(last=False)

    def summary(self):
        with self.lock:
            return summary(list(self.answers.values()))

    def stop(self):
        self.process.terminate()
        self.process.wait()


def counters(dev):
    base = f"/sys/class/net/{dev}/statistics/"
    return time.monotonic(), int(read(base + "rx_bytes") or 0), int(read(base + "tx_bytes") or 0)


def watch():
    over = threading.Event()

    def listen():
        while sys.stdin.buffer.read(1):
            pass
        over.set()
    threading.Thread(target=listen, daemon=True).start()
    pingers, info, last, looked = {}, {"online": False}, None, 0
    can_ping = shutil.which("ping") is not None
    try:
        while not over.is_set():
            if time.monotonic() - looked >= DETAILS_EVERY or not info["online"]:
                was = (info.get("dev"), info.get("gateway"))
                info, looked = details(), time.monotonic()
                if (info.get("dev"), info.get("gateway")) != was:
                    last = None
            hosts = {"internet": INTERNET, "router": info.get("gateway") or ""}
            for name, host in hosts.items():
                p = pingers.get(name)
                if p and (p.host != host or p.process.poll() is not None):
                    p.stop()
                    del pingers[name]
                if can_ping and host and info["online"] and name not in pingers:
                    pingers[name] = Pinger(host)
            out = dict(info)
            if info["online"]:
                now = counters(info["dev"])
                if last and now[0] > last[0]:
                    out["down"] = max(0, now[1] - last[1]) / (now[0] - last[0])
                    out["up"] = max(0, now[2] - last[2]) / (now[0] - last[0])
                last = now
            for name, p in pingers.items():
                out[name] = p.summary()
            print(json.dumps(out), flush=True)
            over.wait(1)
    except BrokenPipeError:
        os.dup2(os.open(os.devnull, os.O_WRONLY), 1)
    finally:
        for p in pingers.values():
            p.stop()


def resolved():
    return run("resolvectl", "status")[0] == 0


def reaches(host, port):
    try:
        with socket.create_connection((host, port), timeout=2):
            return True
    except OSError:
        return False


def resolves(dev, use_resolved, tries=6):
    for _ in range(tries):
        time.sleep(1)
        cmd = ["resolvectl", "query", "--cache=no", "-i", dev, "example.com"] if use_resolved \
            else ["getent", "ahosts", "example.com"]
        if run(*cmd, timeout=5)[0] == 0:
            return True
    return False


def wanted(choice, methods, tls):
    """The settings of a preset, for the address families the connection uses."""
    name, v4, v6 = PRESETS[choice]
    out = {"connection.dns-over-tls": "2" if tls else "-1"}
    for family, ips in (("ipv4", v4), ("ipv6", v6)):
        if methods.get(family + ".method") not in ("disabled", "ignore"):
            out[family + ".dns"] = ",".join(f"{ip}#{name}" if tls else ip for ip in ips)
            out[family + ".ignore-auto-dns"] = "yes"
    return out


def put(now, props):
    args = []
    for field, value in props.items():
        args += [field, tls_number(value) if field == "connection.dns-over-tls" else value]
    code, _, err = run("nmcli", "connection", "modify", now["uuid"], *args)
    if code == 0:
        code, _, err = run("nmcli", "device", "reapply", now["dev"], timeout=20)
    return "" if code == 0 else err or "NetworkManager refused"


def set_dns(choice):
    now = link()
    if not now or not now["uuid"]:
        return "no connection"
    old = properties(now["uuid"], FIELDS)
    if len(old) != len(FIELDS):
        return "the connection could not be read"
    saved = before()
    use_resolved = resolved()
    if choice == "before":
        new = saved.get(now["uuid"])
        if not new:
            return "nothing to go back to"
    elif choice in PRESETS:
        methods = properties(now["uuid"], ["ipv4.method", "ipv6.method"])
        new = wanted(choice, methods, use_resolved and reaches(PRESETS[choice][1][0], 853))
        if now["uuid"] not in saved:
            os.makedirs(STATE, exist_ok=True)
            saved[now["uuid"]] = old
            with open(BEFORE + ".new", "w") as f:
                json.dump(saved, f)
            os.replace(BEFORE + ".new", BEFORE)
    else:
        return "unknown choice"
    error = put(now, new)
    if not error and not resolves(now["dev"], use_resolved):
        error = "names did not resolve"
    if error:
        undo = put(now, old)
        if undo:
            error += "; the old servers could not be put back: " + undo
    return error


def reconnect():
    now = link()
    if now and now["uuid"]:
        code, _, err = run("nmcli", "--wait", "30", "connection", "up", now["uuid"], "ifname", now["dev"], timeout=40)
        return "" if code == 0 else err or "NetworkManager refused"
    # Offline: every wired or wireless device that has lost its connection.
    _, out, _ = run("nmcli", "-e", "no", "-t", "-f", "DEVICE,TYPE,STATE", "device")
    devices = [p[0] for p in (line.split(":") for line in out.splitlines())
               if len(p) >= 3 and p[1] in ("ethernet", "wifi") and p[2] in ("disconnected", "connected")]
    for dev in devices:
        if run("nmcli", "--wait", "30", "device", "connect", dev, timeout=40)[0] == 0:
            return ""
    return "no device to connect"


def main(args):
    if args[:1] == ["watch"]:
        return watch()
    if args[:1] == ["dns"] and len(args) == 2:
        error = set_dns(args[1])
    elif args == ["reconnect"]:
        error = reconnect()
    else:
        sys.exit(__doc__)
    print(json.dumps({"ok": not error, "error": error}))


if __name__ == "__main__":
    main(sys.argv[1:])
