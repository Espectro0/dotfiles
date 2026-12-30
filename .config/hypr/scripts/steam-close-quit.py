#!/usr/bin/env python3
"""Quit Steam completely when its main window ("Steam") is closed,
instead of letting it hide in the tray."""
import json, os, socket, subprocess, time

sig = os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
runtime = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
sock_path = f"{runtime}/hypr/{sig}/.socket2.sock"

# address -> (class, title) for windows already open
windows = {}
try:
    for c in json.loads(subprocess.run(["hyprctl", "clients", "-j"],
                                       capture_output=True, text=True).stdout):
        windows[c["address"].removeprefix("0x")] = (c["class"], c["title"])
except Exception:
    pass

def game_running():
    # Steam launches every game (Steam or non-Steam) under its "reaper"
    return subprocess.run(["pgrep", "-f", "reaper SteamLaunch"],
                          capture_output=True).returncode == 0

def steam_running():
    return subprocess.run(["pgrep", "-f", "Steam/steamrt64/steam"],
                          capture_output=True).returncode == 0

def main_window_exists():
    # The login window also closes (right after login) with class "steam" and
    # title "Steam"; if another such window is open, Steam was not closed.
    try:
        out = subprocess.run(["hyprctl", "clients", "-j"],
                             capture_output=True, text=True).stdout
        return any(c["class"] == "steam" and c["title"] == "Steam"
                   for c in json.loads(out))
    except Exception:
        return True  # when unsure, don't kill Steam

s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.connect(sock_path)
buf = b""
while True:
    data = s.recv(4096)
    if not data:
        break
    buf += data
    *lines, buf = buf.split(b"\n")
    for line in lines:
        ev, _, payload = line.decode(errors="replace").partition(">>")
        if ev == "openwindow":
            addr, _ws, cls, title = (payload.split(",", 3) + ["", "", ""])[:4]
            windows[addr] = (cls, title)
        elif ev == "windowtitlev2":
            addr, _, title = payload.partition(",")
            if addr in windows:
                windows[addr] = (windows[addr][0], title)
        elif ev == "closewindow":
            cls, title = windows.pop(payload, ("", ""))
            if cls == "steam" and title == "Steam":
                time.sleep(4)
                if (steam_running() and not game_running()
                        and not main_window_exists()):
                    subprocess.Popen(["steam", "-shutdown"],
                                     stdout=subprocess.DEVNULL,
                                     stderr=subprocess.DEVNULL)
