#!/usr/bin/env python3
"""Batteries of wireless devices UPower does not know, for DeviceBatteries.qml.

Prints one JSON array per line, only when something changes. Two sources:
  - headsets through HeadsetControl, when that package is installed;
  - mice on a Xenta 1d57:fa60 receiver (Attack Shark X11 and relatives), which
    broadcast "03 <model> 40|41 <state> <percent>"; this only listens.
A line on stdin asks for a fresh reading; the end of stdin stops the program.
"""
import glob
import json
import os
import select
import shutil
import subprocess
import sys
import threading
import time

STATE = os.path.join(os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"),
                     "ryoku", "miyabi")
HISTORY = os.path.join(STATE, "battery-history.tsv")
KEEP_LINES = 2000
RECORD_EVERY = 1800     # an unchanged level is noted again after this long
MOUSE_SILENT = 30       # it reports every 2 s while awake
HEADSET_EVERY = 90
HEADSET_RETRY = 15
HEADSET_MISSES = 3      # one missed answer is not yet a sleeping headset
MOUSE_ID = "00001D57:0000FA60"
MOUSE_USAGE = bytes.fromhex("050a0900a101")     # the collection with the reports
MODELS = {0x55: "Attack Shark X11"}


def parse_mouse(frame):
    """(model, percent, charging, full) from a battery report, else None."""
    if len(frame) != 5 or frame[0] != 3 or frame[2] not in (0x40, 0x41):
        return None
    if frame[3] not in (1, 2, 3) or frame[4] > 100:
        return None
    return frame[1], frame[4], frame[3] == 3, frame[3] == 2


def parse_headsets(text):
    """[(key, name, percent or None, charging)] from `headsetcontrol -b -o json`."""
    out = []
    for d in json.loads(text).get("devices", []):
        if "CAP_BATTERY_STATUS" not in d.get("capabilities", []):
            continue
        battery = d.get("battery", {})
        level = battery.get("level", -1)
        status = battery.get("status")
        charging = status == "BATTERY_CHARGING"
        known = status in ("BATTERY_AVAILABLE", "BATTERY_CHARGING") and 0 <= level <= 100
        key = "%s:%s" % (d.get("id_vendor", "")[2:], d.get("id_product", "")[2:])
        out.append((key, d.get("product") or d.get("device") or "Headset", level if known else None, charging))
    return out


class Board:
    """What is known of every device; prints and records changes."""

    def __init__(self):
        self.lock = threading.Lock()
        self.devices = {}
        self.printed = None
        self.noted = {}
        try:
            with open(HISTORY) as f:
                lines = f.readlines()
            for line in lines:
                at, key, percent, charging = line.rstrip("\n").split("\t")
                self.noted[key] = (float(at), int(percent), charging == "1")
            if len(lines) > KEEP_LINES:
                with open(HISTORY + ".new", "w") as f:
                    f.writelines(lines[-KEEP_LINES // 2:])
                os.replace(HISTORY + ".new", HISTORY)
        except (OSError, ValueError):
            pass

    def last(self, key):
        return self.noted[key][1] if key in self.noted else -1

    def put(self, key, name, kind, percent, charging=False, full=False):
        """percent None: the device is there but does not answer."""
        with self.lock:
            asleep = percent is None
            self.devices[key] = {
                "key": key, "name": name, "kind": kind, "percent": self.last(key) if asleep else percent,
                "charging": charging and not asleep, "full": full and not asleep, "asleep": asleep}
            if not asleep:
                self.note(key, percent, charging)
            self.show()

    def drop(self, key):
        with self.lock:
            if self.devices.pop(key, None):
                self.show()

    def note(self, key, percent, charging):
        now = time.time()
        old = self.noted.get(key)
        if old and old[1:] == (percent, charging) and now - old[0] < RECORD_EVERY:
            return
        self.noted[key] = (now, percent, charging)
        try:
            os.makedirs(STATE, exist_ok=True)
            with open(HISTORY, "a") as f:
                f.write("%d\t%s\t%d\t%d\n" % (now, key, percent, charging))
        except OSError:
            pass

    def show(self):
        line = json.dumps(sorted(self.devices.values(), key=lambda d: (d["kind"], d["name"])))
        if line != self.printed:
            self.printed = line
            print(line, flush=True)


def watch_headsets(board, wake):
    misses = {}
    present = set()
    while True:
        wait = HEADSET_EVERY
        tool = shutil.which("headsetcontrol")
        if tool:
            try:
                found = parse_headsets(subprocess.run([tool, "-b", "-o", "json"], capture_output=True,
                                                      text=True, timeout=20).stdout)
            except (OSError, ValueError, subprocess.TimeoutExpired):
                found = None
            for key, name, percent, charging in found or []:
                misses[key] = 0 if percent is not None else misses.get(key, HEADSET_MISSES) + 1
                if percent is None:
                    wait = HEADSET_RETRY
                if percent is not None or misses[key] >= HEADSET_MISSES:
                    board.put(key, name, "headset", percent, charging)
            if found is not None:
                now = {h[0] for h in found}
                for key in present - now:
                    board.drop(key)
                    misses.pop(key, None)
                present = now
        wake.wait(wait)
        wake.clear()


def find_mouse():
    """(device node, name) of the receiver's reporting interface."""
    for node in glob.glob("/sys/class/hidraw/hidraw*"):
        try:
            with open(node + "/device/uevent") as f:
                if MOUSE_ID not in f.read():
                    continue
            with open(node + "/device/report_descriptor", "rb") as f:
                if MOUSE_USAGE in f.read():
                    return "/dev/" + os.path.basename(node)
        except OSError:
            continue
    return None


def main():
    board = Board()
    wake = threading.Event()
    threading.Thread(target=watch_headsets, args=(board, wake), daemon=True).start()
    key = "1d57:fa60"
    fd = None
    name = "Wireless mouse"
    heard = 0.0
    previous = None
    told = False
    looked = -10.0
    while True:
        now = time.monotonic()
        if fd is None and now - looked >= 5:
            looked = now
            node = find_mouse()
            if node:
                try:
                    fd = os.open(node, os.O_RDONLY | os.O_NONBLOCK)
                    heard, previous = now, None
                except OSError as error:
                    if not told:
                        print("miyabi: no access to the mouse receiver (see README):", error, file=sys.stderr)
                        told = True
        ready = select.select([sys.stdin] + ([fd] if fd is not None else []), [], [], 5)[0]
        if sys.stdin in ready:
            if not os.read(sys.stdin.fileno(), 256):
                return
            wake.set()
        if fd is None:
            continue
        if fd in ready:
            try:
                reading = parse_mouse(os.read(fd, 64))
            except BlockingIOError:
                reading = None
            except OSError:         # unplugged
                os.close(fd)
                fd = None
                board.drop(key)
                continue
            if reading:
                heard = time.monotonic()
                # The first report after it wakes can be a false 100 %, so a
                # level counts once two reports in a row agree.
                if reading == previous:
                    model, percent, charging, full = reading
                    name = MODELS.get(model, "Wireless mouse")
                    board.put(key, name, "mouse", percent, charging, full)
                previous = reading
        if time.monotonic() - heard > MOUSE_SILENT:
            previous = None
            board.put(key, name, "mouse", None)


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
