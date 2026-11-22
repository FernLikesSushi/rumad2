#!/usr/bin/env python3
"""Finds syllabus links for every course in librumad2/data/courses.json.

UPRM department sites are WordPress subsites (www.uprm.edu/<dept>/) with
Yoast/core sitemaps. This walks every subsite's page sitemaps, collects
links whose filename or text names a registry course code, ranks them,
and writes librumad2/data/syllabi.json ({code: [url, ...]}, best first).

    python3 scripts/find_syllabi.py
"""

import concurrent.futures as cf
import html
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COURSES = ROOT / "librumad2/data/courses.json"
OUT = ROOT / "librumad2/data/syllabi.json"
BASE = "https://www.uprm.edu"
# Subsites known from catalog URLs; the rest are discovered from links.
SEED_SLUGS = {"cse", "inme", "oeg", "enfermeria", "asuntosacademicos"}
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; rumad2-syllabus-index)"}

CODE = re.compile(r"(?<![A-Za-z])([A-Za-z]{4})[\s_\-.]*(\d{4})([A-Za-z]?)(?![0-9])")
HREF = re.compile(r"""<a\s[^>]*?href=["']([^"'#]+)["'][^>]*>(.*?)</a>""", re.I | re.S)
LOC = re.compile(r"<loc>\s*([^<\s]+)\s*</loc>")
SLUG = re.compile(r"https?://(?:www\.)?uprm\.edu/([a-z0-9_-]+)/", re.I)
DOC_EXT = (".pdf", ".doc", ".docx")
GOOD = re.compile(r"syllab|prontuario|s[ií]labo|outline|course[-_ ]?description", re.I)
BAD = re.compile(r"curr[ií]cul|secuencia|horario|schedule|catalog|catálogo|plan[-_ ]de|minutes|acta", re.I)


def fetch(url, limit=3_000_000):
    try:
        req = urllib.request.Request(url, headers=HEADERS)
        with urllib.request.urlopen(req, timeout=20) as r:
            if "html" not in r.headers.get("Content-Type", "") and "xml" not in r.headers.get("Content-Type", ""):
                return ""
            return r.read(limit).decode("utf-8", "replace")
    except Exception:
        return ""


MATH_SUBJECTS = {"MATE", "ESMA", "COMP"}
MATH_SYLLABUS = "https://math.uprm.edu/academic/general-syllabus"


def resolves(url):
    """Final URL if it loads (documents must not come back as an HTML error page)."""
    try:
        req = urllib.request.Request(url, headers=HEADERS, method="HEAD")
        with urllib.request.urlopen(req, timeout=20) as r:
            final, ctype = r.geturl(), r.headers.get("Content-Type", "")
    except Exception:
        return None
    if final.lower().endswith(DOC_EXT) or url.lower().endswith(DOC_EXT):
        return final if "html" not in ctype else None
    return final if "html" in ctype else None


def pool_map(fn, items, workers=6):
    with cf.ThreadPoolExecutor(workers) as ex:
        return list(ex.map(fn, items))


def sitemap_urls(slug):
    """Page/attachment URLs from a subsite's sitemaps (news posts skipped)."""
    for index in ("sitemap_index.xml", "wp-sitemap.xml"):
        text = fetch(f"{BASE}/{slug}/{index}")
        if "<sitemapindex" in text:
            break
    else:
        return []
    subs = [u for u in LOC.findall(text) if re.search(r"page|attachment", u) and "post-sitemap" not in u]
    urls = []
    for text in pool_map(fetch, subs):
        urls += LOC.findall(text)
    return urls


def codes_in(text, known):
    found = set()
    for subj, num, suffix in CODE.findall(text):
        code = f"{subj.upper()} {num}{suffix.upper()}"
        if code in known:
            found.add(code)
        elif f"{subj.upper()} {num}" in known:
            found.add(f"{subj.upper()} {num}")
    return found


def collect(known):
    """Candidate syllabus URLs per course code, best first (not yet checked)."""
    # Discover subsites from links on the main site's pages.
    main_pages = []
    for text in pool_map(fetch, LOC.findall(fetch(f"{BASE}/wp-sitemap.xml"))):
        main_pages += LOC.findall(text)
    slugs = set(SEED_SLUGS)
    for text in pool_map(fetch, main_pages + [BASE + "/"]):
        slugs |= {s.lower() for s in SLUG.findall(text)}
    slugs -= {"wp-content", "wp-includes", "wp-admin", "wp-json"}
    print(f"{len(main_pages)} main pages, {len(slugs)} candidate subsites", file=sys.stderr)

    pages = []
    for slug, urls in zip(sorted(slugs), pool_map(sitemap_urls, sorted(slugs), workers=4)):
        if urls:
            print(f"  {slug}: {len(urls)} urls", file=sys.stderr)
        pages += urls
    pages = sorted(set(pages))
    print(f"{len(pages)} pages to scan", file=sys.stderr)

    # (url) -> (score, codes)
    candidates = {}

    def consider(url, label):
        url = html.unescape(url).strip()
        path = urllib.parse.unquote(urllib.parse.urlparse(url).path)
        name = path.rstrip("/").rsplit("/", 1)[-1]
        is_doc = name.lower().endswith(DOC_EXT)
        is_page = "." not in name or name.lower().endswith((".html", ".htm", ".php"))
        if not is_doc and not (is_page and "uprm.edu" in url):
            return
        codes = codes_in(name, known) or (codes_in(label, known) if is_doc else set())
        if not codes or len(codes) > 2:  # curricula etc. list many codes
            return
        hay = name + " " + label
        score = (2 if is_doc else 0) + (3 if GOOD.search(hay) else 0) - (5 if BAD.search(hay) else 0)
        prev = candidates.get(url)
        if prev is None or score > prev[0]:
            candidates[url] = (score, codes)

    def scan(page):
        consider(page, "")
        if page.lower().endswith(DOC_EXT):
            return []
        text = fetch(page)
        return [(u, re.sub(r"<[^>]+>", " ", t)) for u, t in HREF.findall(text)]

    for links in pool_map(scan, pages):
        for url, label in links:
            if url.startswith("/"):
                url = BASE + url
            consider(url, label)

    by_code = {}
    for url, (score, codes) in candidates.items():
        if score < 0:
            continue
        for code in codes:
            by_code.setdefault(code, []).append((score, url))

    # The math department names its syllabi predictably.
    for code in known:
        subj, num = code.split(" ")
        if subj in MATH_SUBJECTS:
            url = f"{MATH_SYLLABUS}/{subj.lower()}/{subj.capitalize()}{num}.pdf"
            by_code.setdefault(code, []).append((4, url))

    return {
        code: [u for _, u in sorted(set(entries), key=lambda e: (-e[0], e[1]))]
        for code, entries in by_code.items()
    }


def main():
    known = {c["code"] for c in json.loads(COURSES.read_text())["courses"]}
    cache = Path(sys.argv[sys.argv.index("--cache") + 1]) if "--cache" in sys.argv else None
    if cache and cache.exists():
        ranked = json.loads(cache.read_text())
    else:
        ranked = collect(known)
        if cache:
            cache.write_text(json.dumps(ranked, indent=1))
    urls = sorted({u for us in ranked.values() for u in us})
    alive = dict(zip(urls, pool_map(resolves, urls, workers=8)))
    result = {}
    for code in sorted(ranked):
        live = [alive[u] for u in ranked[code] if alive[u]]
        if live:
            result[code] = list(dict.fromkeys(live))[:3]
    print(f"{sum(map(bool, alive.values()))}/{len(urls)} candidate urls resolve", file=sys.stderr)
    OUT.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    print(f"syllabi found for {len(result)}/{len(known)} courses -> {OUT}", file=sys.stderr)


if __name__ == "__main__":
    main()
