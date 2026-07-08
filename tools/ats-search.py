#!/usr/bin/env python3
"""Deterministic ATS job-board client — Greenhouse, Ashby, Lever.

Why this exists: LLM-driven "fetch the board and read it" is noisy and rots
(a closed role can render thin-but-not-error and get mis-scored Tier 1). These
public board JSON APIs are the source of truth: they return the live postings
and 404 when a role is gone. `/job-search-discover` shells out to this instead
of scraping, so liveness + extraction are deterministic and cheap.

Stdlib only (urllib) — no pip install, nothing for CI or users to set up.

Usage:
  ats-search.py search   <greenhouse|ashby|lever> <board-slug> [--query KW] [--limit N]
  ats-search.py liveness <greenhouse|ashby|lever> <board-slug> <job-id>

`search` prints a JSON array of {ats,id,title,location,department,url,updated}.
`liveness` prints {"live": true|false, "id": ...}. Board-not-found is an empty
result (exit 0, note on stderr); only network/transport errors exit non-zero.

Extend it: add a `parse_<ats>` + a BOARD_URL entry and register it in DISPATCH.
"""
import json
import sys
import urllib.request
import urllib.error

TIMEOUT = 15
UA = "agentic-job-search/ats-search (+https://github.com/raunaqrewari/agentic-job-search)"

BOARD_URL = {
    "greenhouse": "https://boards-api.greenhouse.io/v1/boards/{slug}/jobs?content=false",
    "ashby":      "https://api.ashbyhq.com/posting-api/job-board/{slug}",
    "lever":      "https://api.lever.co/v0/postings/{slug}?mode=json",
}


def _rec(ats, id_, title, location, department, url, updated):
    """Normalize any board's posting into the common schema."""
    return {
        "ats": ats, "id": str(id_) if id_ is not None else None,
        "title": (title or "").strip(),
        "location": (location or "").strip() or None,
        "department": (department or "").strip() or None,
        "url": url, "updated": updated,
    }


def parse_greenhouse(data):
    out = []
    for j in (data or {}).get("jobs", []):
        loc = (j.get("location") or {}).get("name")
        dept = ", ".join(d.get("name", "") for d in j.get("departments", []) if d.get("name"))
        out.append(_rec("greenhouse", j.get("id"), j.get("title"), loc, dept,
                        j.get("absolute_url"), j.get("updated_at")))
    return out


def parse_ashby(data):
    out = []
    for j in (data or {}).get("jobs", []):
        if j.get("isListed") is False:
            continue
        out.append(_rec("ashby", j.get("id"), j.get("title"), j.get("location"),
                        j.get("department") or j.get("team"),
                        j.get("jobUrl"), j.get("publishedDate") or j.get("updatedAt")))
    return out


def parse_lever(data):
    out = []
    for j in (data or []):
        cats = j.get("categories") or {}
        out.append(_rec("lever", j.get("id"), j.get("text"), cats.get("location"),
                        cats.get("team"), j.get("hostedUrl"), j.get("createdAt")))
    return out


DISPATCH = {"greenhouse": parse_greenhouse, "ashby": parse_ashby, "lever": parse_lever}


def fetch_json(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
        return json.loads(r.read().decode("utf-8"))


def search(ats, slug, query=None, limit=None):
    if ats not in DISPATCH:
        raise SystemExit(f"unknown ATS '{ats}' (known: {', '.join(DISPATCH)})")
    url = BOARD_URL[ats].format(slug=slug)
    try:
        data = fetch_json(url)
    except urllib.error.HTTPError as e:
        if e.code == 404:
            print(f"[ats-search] board not found: {ats}/{slug} (404)", file=sys.stderr)
            return []
        raise
    records = DISPATCH[ats](data)
    if query:
        q = query.lower()
        records = [r for r in records if q in r["title"].lower()]
    if limit:
        records = records[: int(limit)]
    return records


def liveness(ats, slug, job_id):
    """A posting is live iff it's still in the board's current listing."""
    try:
        for r in search(ats, slug):
            if r["id"] == str(job_id):
                return {"live": True, "id": str(job_id), "url": r["url"], "title": r["title"]}
        return {"live": False, "id": str(job_id)}
    except urllib.error.URLError as e:
        return {"live": None, "id": str(job_id), "error": str(e)}


def main(argv):
    if len(argv) < 4 or argv[1] not in ("search", "liveness"):
        print(__doc__)
        return 2
    cmd, ats, slug = argv[1], argv[2], argv[3]
    rest = argv[4:]
    if cmd == "search":
        query = limit = None
        i = 0
        while i < len(rest):
            if rest[i] in ("--query", "-q") and i + 1 < len(rest):
                query = rest[i + 1]; i += 2
            elif rest[i] in ("--limit", "-n") and i + 1 < len(rest):
                limit = rest[i + 1]; i += 2
            else:
                i += 1
        try:
            print(json.dumps(search(ats, slug, query, limit), indent=2))
        except urllib.error.URLError as e:
            print(f"[ats-search] network error for {ats}/{slug}: {e}", file=sys.stderr)
            return 3
        return 0
    else:  # liveness
        if not rest:
            print("liveness requires a <job-id>", file=sys.stderr); return 2
        print(json.dumps(liveness(ats, slug, rest[0])))
        return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
