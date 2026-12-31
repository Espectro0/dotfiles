#!/usr/bin/env python3
"""Wallpaper picker backend: list | current | apply <path>. Prints JSON."""
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

FOLDER = Path.home() / "Pictures/wallpapers"
STATE = Path.home() / ".local/state/wallpaper-picker/current.json"
CACHE = Path.home() / ".cache/wallpaper-picker"

KINDS = {
    ".jpg": "image", ".jpeg": "image", ".png": "image", ".webp": "image",
    ".gif": "gif",
    ".mp4": "video", ".webm": "video", ".mkv": "video", ".mov": "video",
}
THUMB = "scale=480:270:force_original_aspect_ratio=increase,crop=480:270"
# Qt rejects huge images and may lack codecs (webp), so stills are drawn from a PNG
STILL = "scale='min(3840,iw)':'min(3840,ih)':force_original_aspect_ratio=decrease"

# Image beside the rofi launcher (~/.config/rofi/launcher.rasi), center crop
LAUNCHER = "scale=540:690:force_original_aspect_ratio=increase,crop=540:690"


def frame(source, target, video_filter=None):
    """Write the first frame of source as a PNG. False if it cannot be decoded."""
    target.parent.mkdir(parents=True, exist_ok=True)
    partial = target.with_name(f".{os.getpid()}-{target.name}")
    args = ["ffmpeg", "-v", "error", "-y"]
    if KINDS.get(source.suffix.lower()) == "image" and "%" in source.name:
        args += ["-f", "image2", "-pattern_type", "none"]    # %d is not a sequence here
    args += ["-i", f"file:{source}", "-frames:v", "1", "-update", "1"]
    if video_filter:
        args += ["-vf", video_filter]
    ok = subprocess.run(args + [str(partial)], capture_output=True).returncode == 0
    if ok and partial.is_file():
        partial.replace(target)
        return True
    partial.unlink(missing_ok=True)
    return False


def item(path, cache):
    """Entry for one file, or None if it is not a usable wallpaper."""
    kind = KINDS.get(path.suffix.lower())
    if not kind or not path.is_file():
        return None
    key = hashlib.sha1(os.fsencode(f"{path}\0{path.stat().st_mtime_ns}")).hexdigest()
    thumb = cache / "thumbs" / f"{key}.png"
    if not thumb.is_file() and not frame(path, thumb, THUMB):
        return None
    return {"path": str(path), "name": path.name, "kind": kind, "thumb": str(thumb)}


def with_display(entry, cache):
    """Add the file the desktop draws: a PNG for stills, the original otherwise."""
    if entry["kind"] != "image":
        return {**entry, "display": entry["path"]}
    target = cache / "stills" / Path(entry["thumb"]).name
    if not target.is_file() and not frame(Path(entry["path"]), target, STILL):
        return None
    return {**entry, "display": str(target)}


def scan(folder, cache):
    if not folder.is_dir():
        return []
    paths = sorted(folder.iterdir(), key=lambda p: p.name.lower())
    return [entry for entry in (item(p, cache) for p in paths) if entry]


def apply(path, state, cache):
    entry = item(path, cache)
    entry = entry and with_display(entry, cache)
    if not entry or not frame(path, cache / "lock.png"):
        raise ValueError(f"not a usable wallpaper: {path}")
    frame(path, cache / "launcher.png", LAUNCHER)
    state.parent.mkdir(parents=True, exist_ok=True)
    partial = state.with_suffix(".tmp")
    partial.write_text(json.dumps(entry))
    partial.replace(state)
    return entry


def current(folder, state, cache):
    try:
        saved = Path(json.loads(state.read_text())["path"])
        entry = item(saved, cache)
        entry = entry and with_display(entry, cache)
    except (OSError, ValueError, KeyError, TypeError):
        entry = None
    if entry:
        if not (cache / "lock.png").is_file():
            frame(saved, cache / "lock.png")
        if not (cache / "launcher.png").is_file():
            frame(saved, cache / "launcher.png", LAUNCHER)
        return entry
    entries = scan(folder, cache)
    return apply(Path(entries[0]["path"]), state, cache) if entries else None


def main(argv):
    if argv == ["list"]:
        result = scan(FOLDER, CACHE)
    elif argv == ["current"]:
        result = current(FOLDER, STATE, CACHE)
    elif len(argv) == 2 and argv[0] == "apply":
        result = apply(Path(argv[1]), STATE, CACHE)
    else:
        sys.exit("usage: wallpapers.py list | current | apply <path>")
    print(json.dumps(result))


if __name__ == "__main__":
    main(sys.argv[1:])
