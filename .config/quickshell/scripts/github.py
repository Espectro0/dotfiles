#!/usr/bin/env python3
"""GitHub stats for the desktop widget, through the `gh` CLI (already logged in).
Contribution grid (last 16 weeks), yearly total, streaks, repos/stars/followers
and the latest pushed commits. Prints one JSON line."""
import json, subprocess
from datetime import datetime, timezone

WEEKS = 16

def gh(*args):
    return json.loads(subprocess.run(["gh", *args], capture_output=True, text=True, timeout=30, check=True).stdout)

def ago(ts):
    s = (datetime.now(timezone.utc) - datetime.fromisoformat(ts.replace("Z", "+00:00"))).total_seconds()
    for unit, n in (("d", 86400), ("h", 3600), ("m", 60)):
        if s >= n:
            return f"{int(s // n)}{unit}"
    return "now"

Q = """query { viewer {
  login
  followers { totalCount }
  repositories(ownerAffiliations: OWNER, first: 100) { totalCount nodes { stargazerCount } }
  recent: repositories(ownerAffiliations: OWNER, first: 4, orderBy: {field: PUSHED_AT, direction: DESC}) { nodes {
    name defaultBranchRef { target { ... on Commit { history(first: 1) { nodes { messageHeadline committedDate } } } } } } }
  contributionsCollection { contributionCalendar { totalContributions
    weeks { contributionDays { contributionCount date } } } }
} }"""

try:
    v = gh("api", "graphql", "-f", "query=" + Q)["data"]["viewer"]
    cal = v["contributionsCollection"]["contributionCalendar"]
    days = [d for w in cal["weeks"] for d in w["contributionDays"]]
    counts = [d["contributionCount"] for d in days]

    # Streaks (today with 0 doesn't break the current streak yet)
    best = cur = run = 0
    for c in counts:
        run = run + 1 if c else 0
        best = max(best, run)
    for i, c in enumerate(reversed(counts)):
        if c:
            cur += 1
        elif i > 0:
            break

    # Grid: last WEEKS weeks, each a list of 7 levels 0-4
    top = max(counts[-WEEKS * 7:] or [1]) or 1
    grid = []
    for w in cal["weeks"][-WEEKS:]:
        col = [min(4, -(-d["contributionCount"] * 4 // top)) for d in w["contributionDays"]]
        grid.append(col + [-1] * (7 - len(col)))   # -1 = future day

    recent = []
    for r in v["recent"]["nodes"]:
        ref = r.get("defaultBranchRef") or {}
        for c in ((ref.get("target") or {}).get("history") or {}).get("nodes", []):
            recent.append({"repo": r["name"], "msg": c["messageHeadline"], "ago": ago(c["committedDate"])})

    print(json.dumps({
        "ok": True, "login": v["login"], "total": cal["totalContributions"],
        "best": best, "current": cur, "grid": grid,
        "repos": v["repositories"]["totalCount"],
        "stars": sum(r["stargazerCount"] for r in v["repositories"]["nodes"]),
        "followers": v["followers"]["totalCount"], "recent": recent[:4],
    }))
except Exception as e:
    print(json.dumps({"ok": False, "error": str(e)}))
