#!/usr/bin/env python3
"""Finds syllabus links for every course in librumad2/data/courses.json.

UPRM department sites are WordPress subsites (www.uprm.edu/<dept>/) with
Yoast/core sitemaps. This walks every subsite's page sitemaps, collects
links whose filename or text names a registry course code, ranks them,
and writes rumad2_ui/assets/syllabi.json ({code: [url, ...]}, best first, every link that loads).

    python3 scripts/find_syllabi.py
"""

import concurrent.futures as cf
import html
import json
import re
import sys
import urllib.parse
import urllib.error
import urllib.request
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COURSES = ROOT / "librumad2/data/courses.json"
OUT = ROOT / "rumad2_ui/assets/syllabi.json"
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


EXAM = re.compile(r"exam|final|parcial|modificaci|[-_]\d_\d?(sem|ver)", re.I)


def quote(url):
    """Percent-encode non-ASCII characters (accented filenames), and use
    https: plain http to www.uprm.edu times out."""
    if url.startswith("http://") and "uprm.edu" in url:
        url = "https://" + url[len("http://"):]
    return urllib.parse.quote(url, safe=":/%?=&#+~@!$,;'()*[]")


def resolves(url):
    """The URL to keep, or None only if it is verified gone (404/410, or an
    HTML page where a document should be). Timeouts and other errors keep
    the link: unreachable is not the same as non-existent."""
    for attempt in range(3):
        for method in ("HEAD", "GET"):
            try:
                req = urllib.request.Request(quote(url), headers=HEADERS, method=method)
                with urllib.request.urlopen(req, timeout=30) as r:
                    final, ctype = r.geturl(), r.headers.get("Content-Type", "")
                if url.lower().endswith(DOC_EXT) and "html" in ctype:
                    return None  # an error page, not the document
                return final
            except urllib.error.HTTPError as e:
                if e.code in (404, 410):
                    return None
            except Exception:
                pass
        time.sleep(2 * (attempt + 1))
    return url  # never answered: keep, unverified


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
        score = (2 if is_doc else 0) + (3 if GOOD.search(hay) else 0) - (5 if BAD.search(hay) else 0) - (2 if EXAM.search(name) else 0)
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

    return {
        code: [u for _, u in sorted(set(entries), key=lambda e: (-e[0], e[1]))]
        for code, entries in by_code.items()
    }


def main():
    known = {c["code"] for c in json.loads(COURSES.read_text())["courses"]}
    cache = Path(sys.argv[sys.argv.index("--cache") + 1]) if "--cache" in sys.argv else None
    if "--recheck" in sys.argv:
        ranked = {}  # only re-verify what is already in syllabi.json
    elif cache and cache.exists():
        ranked = json.loads(cache.read_text())
    else:
        ranked = collect(known)
        if cache:
            cache.write_text(json.dumps(ranked, indent=1))
    if OUT.exists():  # never lose a link we already had
        for code, old in json.loads(OUT.read_text()).items():
            ranked[code] = list(dict.fromkeys(ranked.get(code, []) + old))
    urls = sorted({u for us in ranked.values() for u in us})
    alive = dict(zip(urls, pool_map(resolves, urls, workers=3)))
    result = {}
    for code in sorted(ranked):
        live = [alive[u] for u in ranked[code] if alive[u]]
        live.sort(key=lambda u: bool(EXAM.search(u.rstrip("/").rsplit("/", 1)[-1])))
        if live:
            result[code] = list(dict.fromkeys(live))
    dead = [u for u in urls if not alive[u]]
    print(f"{len(urls) - len(dead)}/{len(urls)} links kept; {len(dead)} verified gone", file=sys.stderr)
    OUT.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    print(f"syllabi found for {len(result)}/{len(known)} courses -> {OUT}", file=sys.stderr)


if __name__ == "__main__":
    main()
