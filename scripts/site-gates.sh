#!/bin/bash
# site-gates.sh — the landing page's source gates, S-1..S-10 and S-14..S-18, in ui-gates.sh's idiom
# (Ferry's scripts/ui-gates.sh: red(), rc=0 per gate, `|| true` on every count, a
# $TMP from mktemp with a trap, `command grep`; controls FIRST — a gate is believed
# only after its net has been seen to catch a mutation).
#
# Usage:  bash scripts/site-gates.sh                 # from the site root; all fifteen
#         FERRY_SITE_GATES="s3 s7" bash scripts/site-gates.sh   # by name
# Prints one `S-n GREEN (…)` line per gate, `RED: …` per failure, then
# `==> site-gates: ok` or `==> site-gates: FAILED` (exit 1). perl, python3, sips,
# cmp and stat only — no npm, no node, nothing installed (06-UI-SPEC § 13).
#
# The contract is Ferry's .planning/phases/06-signed-build/06-UI-SPEC.md § 11.1
# (S-1..S-9) and 06-CONTEXT.md P6-D-20 (S-10, the privacy page). Every gate states
# what it prints when the guarded thing is absent, and that print is a failure.
# The positive controls are mutated copies (or synthetic lines) in $TMP — the
# site's analog of ui-gates.sh's plant_last: with no glob of files here, "the net
# sees the last file" becomes "the net sees the mutation".
#
#   gate  guards                                        absent -> prints
#   S-1   one source, three byte-identical copies       RED: no i/index.html — …
#         (index.html = 404.html = i/index.html)        RED: <f> differs from index.html (…)
#   S-2   INVERTED 2026-09-15 (D-15); the one button     RED: <f>: App Store anchor … = N
#         became the three store links when Ferry went   RED: <f>: Google Play anchor … = N
#         to its four public stores. In the RAW bytes    RED: <f>: Microsoft Store anchor … = N
#         of all four served copies: each store's        RED: <f>: N line(s) carrying a
#         anchor (id=store-apple, store-google,          testflight.apple.com/join link …
#         store-microsoft) exactly once, and TestFlight  RED: <f>: N 'id="get-ferry"' …
#         GONE — zero testflight.apple.com/join, zero    RED: <f>: N line(s) carrying
#         id="get-ferry", no TESTFLIGHT_JOIN_URL token,  'testflight' in any case …
#         zero 'testflight' in any case, no target=_blank.
#         It reads `raw`, never strip_html: commit A
#         (P6-D-18) proved a link inside an HTML comment
#         is invisible to every gate that strips
#         comments — and still served
#   S-3   the preview card: seven og: tags exact; og.png RED: og:title = "Ferry" sites = N
#         1200x630, < 300000 bytes, and THAT drawing —   RED: no og.png (…)
#         four pixels read from a BMP (ground, ground,   RED: og.png pixel (x,y) is #RRGGBB, expected #…
#         hull, wave), ±2 per channel
#   S-4   INVERTED 2026-09-15 (D-14): the fragment      RED: ferry:// sites = N in the raw bytes …
#         fallback is GONE — ferry:// zero times in the  RED: 'Already have Ferry? Open it' anchor = N
#         raw bytes, no open-ferry anchor and no         RED: the invite-only rule … = N
#         id="open-ferry"; the invite-only rules are now
#         #invite and #again, written exactly so; the
#         path switch; no visibility/opacity hiding
#   S-5   nothing leaves the page: zero request         RED: location.hash sites = N in the raw
#         patterns, one inline script, location.hash      bytes (expected 0 …)
#         ZERO times in the RAW bytes (INVERTED         RED: referrer no-referrer meta = N
#         2026-09-15, D-14: the page does not read the
#         fragment at all), no parse/log calls, the
#         no-referrer meta
#   S-6   every sentence verbatim; the one sentence ×3;  RED: sentence missing from the page: "…"
#         V-2's never list and the voice list = 0 over   RED: N never-list hit(s) …
#         visible text + content= values; html lang=en
#   S-7   the AASA: valid JSON, one detail, the app id,  RED: AASA components are [...] (expected
#         components exactly ['/i/*', '/o/*']            exactly ['/i/*', '/o/*'] — P6-D-11 …)
#   S-8   Harbor's twelve variable values; exactly 18    RED: --muted: #525C67 = 0 …
#         hex literals; weights ⊆ {400,600}; sizes ⊆     RED: font-weight outside {400, 600}: …
#         {17px,2rem,1rem,0.882rem} all three rems;      RED: spacing numerals off the scale: …
#         -apple-system-body once; spacing on the 4-pt   RED: font: -apple-system-body = 0
#         scale; no animation/shadow/outline/zoom lock   RED: N 'box-shadow' …
#   S-9   the tile is render-icon.swift's drawing: the   RED: tile: '<pattern>' = N
#         seven literals once each; no gradient/opacity/ RED: tile: N 'linearGradient' …
#         img; one svg
#   S-10  privacy/index.html (P6-D-20): the three        RED: no privacy/index.html (…)
#         sentences; never list + voice list = 0; no     RED: privacy sentence missing: "…"
#         script; S-5's request patterns 0; lang=en; the RED: privacy/index.html's <style> block differs …
#         <style> block byte-identical to index.html's;
#         14 hex literals; one <a href="/">; no-referrer;
#         and index.html's footer links /privacy once
#   S-14  the fallback and the link STAY gone (D-17,     RED: the served set has a page S-14 does
#         widened by ruling 38). The HTML set is           not cover: <path> …
#         DISCOVERED (git ls-files '*.html') and must     RED: <f>: N line(s) carrying '<string>'
#         equal S14_FILES — seven pages, the four served  (expected 0 — …)
#         copies, the privacy, support, terms pages. In each: RED: <f>: N line(s) carrying the host
#         the five strings above, zero; the TestFlight     '<host>' case-insensitively …
#         host, zero,
#         CASE-INSENSITIVELY. And in each served copy      RED: <f>: the store button's host
#         each of the three store hosts (apps.apple.com,   '<host>' = N (expected exactly 1) …
#         play.google.com, apps.microsoft.com) exactly
#         once, so no absence clause is satisfiable by
#         deleting the page (this script carries every
#         forbidden string itself: it reads *.html, never .sh, D-17)
#   S-15  .well-known/assetlinks.json (ferry-android     RED: no .well-known/assetlinks.json — …
#         A5.7.3): one statement, handle_all_urls,       RED: sha256_cert_fingerprints are [...]
#         android_app com.indiagram.ferry, and the four    (expected exactly [...], by value …)
#         SHA-256 fingerprints by value and in order
#   S-16  the invite page serves Android (A5.7.3): the   RED: not exactly once (0): <p id=…
#         approved links paragraph verbatim once; the    RED: rule not exactly once (0): …
#         three rules and the user-agent switch written  RED: N line(s) carrying play.google.com
#         exactly so; ONE Play link in the raw bytes,      (expected exactly 1) …
#         the id=store-google anchor; no market://       RED: N line(s) carrying market:// …
#   S-17  support/index.html (Ferry 10.2.10's App Store  RED: no support/index.html (…)
#         support URL): the one sentence; the one        RED: support/index.html: the address … = N
#         address exactly once in the raw bytes, no      RED: support/index.html: N other
#         other email-shaped string, no mailto, form or    email-shaped string(s) …
#         embed; S-10's no-script, no-request, lists,
#         lang, style block, 14 hex and way back
#   S-18  terms/index.html (Ferry 13.2.1.3's terms, the   RED: no terms/index.html (…)
#         app's termsHeading/Legal/Harm/Yours strings,     RED: terms/index.html: the terms sentence = N
#         approved 2026-12-09): the h1 and the three       RED: terms/index.html's <style> block differs …
#         sentences verbatim, each once; S-10's no-
#         script, no-request, lists, lang, style block,
#         14 hex, way back, no-referrer; and index.html's
#         footer links /terms/ once
set -euo pipefail
cd "$(dirname "$0")/.."

FAILED=0
red() { echo "RED: $*"; FAILED=1; return 1; }

# Every scratch file a control writes lives here and is removed on exit. The
# directory and the traps are Ferry's pinned shapes (08-CONTEXT.md D-29/D-30 as
# amended by rulings 17 and 21, 2026-09-15): macOS `mktemp -d -t` IGNORES TMPDIR
# and lands in /var/folders whatever the caller set, so the parent is spelled out
# ($D, never /tmp); and each signal trap cleans, disarms itself and re-raises, so
# a parent sees death-by-signal instead of a plain status.
D="${TMPDIR:-$(getconf DARWIN_USER_TEMP_DIR)}"
TMP=$(mktemp -d "$D/site-gates.XXXXXX")
cleanup() { local st=$?; rm -rf "$TMP"; return "$st"; }
trap cleanup EXIT
trap 'cleanup || :; trap - INT; kill -INT $$' INT
trap 'cleanup || :; trap - TERM; kill -TERM $$' TERM
trap 'cleanup || :; trap - HUP; kill -HUP $$' HUP

# --- helpers (06-UI-SPEC § 11.1 header, verbatim) ---------------------------
# strip_html FILE — the source with HTML comments removed (the commented Get
# Ferry anchor of commit A is invisible to every gate that reads this).
strip_html() { perl -0777 -pe 's/<!--.*?-->//gs' "$1"; }
# page_text FILE — the visible text plus every content="…" value; scripts,
# styles and tags fall away (hrefs go with their tags). The content= value is
# moved to just AFTER its tag's closing `>` before the tags are stripped: the
# UI-SPEC's header form substituted it in place, inside the tag, and the tag
# strip that follows ate it (S-6's control 2 measured 1 where 3 was expected,
# 2026-09-09). Written this way the value survives and the count is 3.
page_text() { strip_html "$1" | perl -0777 -pe 's/<script>.*?<\/script>//gs; s/<style>.*?<\/style>//gs; s/content="([^"]*)"([^>]*>)/$2 $1 /g; s/<[^>]+>/ /g'; }
# raw FILE — the bytes as SERVED, comments and all. Every ABSENCE clause below
# reads this and never strip_html: a link or a ferry:// href inside an HTML
# comment is served, is one view-source away, and strip_html (above) drops
# exactly that — the hole commit A's commented anchor went through (D-15,
# 08-PATTERNS.md § J2). A gate that says "gone" must read what is sent.
raw() { cat "$1"; }

# V-2's never list (ui-gates.sh V2_REGEX), applied to the page's visible text
# and content= values (06-UI-SPEC § 7.2), and the page's voice list (§ 7.1).
NEVER_REGEX='\b(relay|derp|direct|token|secret|key|path|offset|bytes?|log|hex|blob|sftp|ssh|tailcat|magicsock)\b|0x[0-9a-f]+|[0-9]+ ?%|\b[0-9]+([.,][0-9]+)? ?(k|m|g|t)?b\b'
VOICE_REGEX='\b(beta|build|version|install|download|app store|expire[sd]?|testflight|private testing)\b'

# S-5's request/read patterns — shared with S-10 (the privacy page loads nothing).
REQUEST_PATTERNS=('fetch(' 'XMLHttpRequest' 'sendBeacon' '<script src' '<link rel="stylesheet"' 'src="http' '@import' 'url(http' 'location.search' 'document.referrer' 'document.cookie' 'localStorage' 'location.href' 'window.open' 'http-equiv="refresh"')

# The BMP pixel reader (V-18's header parsing — ui-gates.sh V18_SCAN: pixel
# offset at byte 10, width/height at 18, bpp at 28, bottom-up unless h < 0,
# rows padded to 4 bytes, BGR order). Args: BMP, then x,y,RRGGBB triples.
# Prints `x,y,#RRGGBB` per point, with ` expected #RRGGBB` appended when the
# reading is more than ±2 per channel from the expectation.
PX_VERIFY='
import struct, sys
b = open(sys.argv[1], "rb").read()
off = struct.unpack_from("<I", b, 10)[0]
w, h = struct.unpack_from("<ii", b, 18)
bpp = struct.unpack_from("<H", b, 28)[0]
top_down = h < 0
h = abs(h)
row = ((bpp * w + 31) // 32) * 4
bpx = bpp // 8
for arg in sys.argv[2:]:
    xs, ys, exp = arg.split(",")
    x, y = int(xs), int(ys)
    r = y if top_down else h - 1 - y
    p = off + r * row + x * bpx
    got = (b[p + 2], b[p + 1], b[p])
    want = tuple(int(exp[i:i + 2], 16) for i in (0, 2, 4))
    line = "%d,%d,#%02X%02X%02X" % (x, y, got[0], got[1], got[2])
    if any(abs(g - e) > 2 for g, e in zip(got, want)):
        line += " expected #%s" % exp.upper()
    print(line)
'
# V-18's control bitmap shape (ui-gates.sh v18 Control 2: 40 × 40, 24-bit,
# top-down, solid) with the ground's TRUE bytes — BGR 9E,5E,1B = #1B5E9E.
# V-18's own bytes [120, 60, 27] decode to #1B3C78 (measured 2026-09-09 by
# this reader; V-18 only needs min(R,G,B) < 128 there, so it never noticed),
# which is not the ground S-3 compares against.
BLANK_BMP='
import struct, sys
w = h = 40; row = ((24 * w + 31) // 32) * 4
px = bytes([0x9E, 0x5E, 0x1B]) * w + b"\0" * (row - 3 * w)
body = px * h
hdr = b"BM" + struct.pack("<IHHI", 54 + len(body), 0, 0, 54)
dib = struct.pack("<iiiHHIIiiII", 40, w, -h, 1, 24, 0, len(body), 2835, 2835, 0, 0)
open(sys.argv[1], "wb").write(hdr + dib + body)
'

# ---------------------------------------------------------------------------
# S-1 — one source, three byte-identical copies (§ 5.1, D-1). Absent (8400e2e):
# `RED: no i/index.html — …` (measured: absent; 404.html identical).
# P7-D-21 (2026-09-10) adds the third: /o/ must answer 200, not 404, because a 404
# is a lie told to every link-preview fetcher and cache that touches a nudge URL in a
# chat thread — and the page it must answer with is the GENERIC one, never the invite
# state, whose "Already have Ferry? Open it" is precisely wrong for a visitor who is
# there because they do not have Ferry. Hence a byte-identical cp, not a new page.
s1() {
  local rc=0 f
  # Control: cmp must see one appended byte.
  cp index.html "$TMP/copy.html"; printf 'x' >> "$TMP/copy.html"
  if cmp -s index.html "$TMP/copy.html"; then red "control: cmp did not see one appended byte"; return 1; fi
  echo "    control ok (cmp sees one appended byte on a \$TMP copy)"
  for f in 404.html i/index.html o/index.html; do
    test -f "$f" || { red "no $f — /i/ answers 404 without i/index.html, /o/ answers 404 without o/index.html (P7-D-21), and 404.html is every other path"; rc=1; continue; }
    cmp -s index.html "$f" || { red "$f differs from index.html (one source, three copies — cp it)"; rc=1; }
  done
  test "$rc" -eq 0 || return 1
  echo "S-1 GREEN (404.html, i/index.html and o/index.html are byte-identical to index.html)"
}

# ---------------------------------------------------------------------------
# S-2 — the one button, and the withdrawn link (§ 5.4, LINK-01; D-15,
# 2026-09-15). INVERTED. Until WIRE ships (Phase 9 restores the link from
# fe05f53's one-line diff) the public TestFlight join link and its Get Ferry
# anchor are OFF the served bytes, so what this gate asserts is an ABSENCE —
# zero testflight.apple.com/join and zero id="get-ferry" in EVERY served copy —
# next to the one button that stays. All four copies, not index.html alone: S-1
# says they are identical, and a gate that trusts another gate's clause for its
# own subject is one refactor away from measuring nothing.
#
# ⚠ It reads `raw`, NEVER strip_html. Commit A (P6-D-18) is the measurement:
# an anchor inside an HTML comment is served, is one view-source away, and was
# invisible to every gate that strips comments — which is what the header above
# used to describe as normal. Control 3 plants the link COMMENTED OUT for
# exactly that reason.
#
# s2_check prints problem lines for a file (no RED prefix) so the control can run
# the very code the verdict runs.
S2_APPLE='<a[^>]*id="store-apple"[^>]*href="https://apps\.apple\.com/[^"?#]+"[^>]*>[^<]+</a>'
S2_GOOGLE='<a[^>]*id="store-google"[^>]*href="https://play\.google\.com/[^"]+"[^>]*>[^<]+</a>'
S2_MS='<a[^>]*id="store-microsoft"[^>]*href="https://apps\.microsoft\.com/[^"?#]+"[^>]*>[^<]+</a>'
S2_JOIN='testflight\.apple\.com/join'
s2_check() {
  local f=$1 s n
  s=$(raw "$f")
  n=$(printf '%s\n' "$s" | command grep -cE "$S2_APPLE" || true)
  test "$n" -eq 1 || echo "$f: App Store anchor (id=store-apple, an https://apps.apple.com/ href, a text label, one line) = $n (expected exactly 1)"
  n=$(printf '%s\n' "$s" | command grep -cE "$S2_GOOGLE" || true)
  test "$n" -eq 1 || echo "$f: Google Play anchor (id=store-google, an https://play.google.com/ href, a text label, one line) = $n (expected exactly 1)"
  n=$(printf '%s\n' "$s" | command grep -cE "$S2_MS" || true)
  test "$n" -eq 1 || echo "$f: Microsoft Store anchor (id=store-microsoft, an https://apps.microsoft.com/ href, a text label, one line) = $n (expected exactly 1)"
  n=$(printf '%s\n' "$s" | command grep -cE "$S2_JOIN" || true)
  test "$n" -eq 0 || echo "$f: $n line(s) carrying a testflight.apple.com/join link (expected 0 — the public link is withdrawn until WIRE ships: D-15, D-16)"
  n=$(printf '%s\n' "$s" | command grep -cF 'id="get-ferry"' || true)
  test "$n" -eq 0 || echo "$f: $n 'id=\"get-ferry\"' (expected 0 — the Get Ferry button came off with the link)"
  n=$(printf '%s\n' "$s" | command grep -c 'TESTFLIGHT_JOIN_URL' || true)
  test "$n" -eq 0 || echo "$f: TESTFLIGHT_JOIN_URL token present ($n) — neither the token nor the link belongs on the page"
  n=$(printf '%s\n' "$s" | command grep -c 'target="_blank"' || true)
  test "$n" -eq 0 || echo "$f: $n target=_blank — the button opens in the same tab"
  n=$(printf '%s\n' "$s" | command grep -ci 'testflight' || true)
  test "$n" -eq 0 || echo "$f: $n line(s) carrying 'testflight' in any case (expected 0 — Ferry has no TestFlight round: it is on four public stores, and no button, link, text or id of TestFlight belongs on the page)"
  return 0
}
s2() {
  local rc=0 n out line f t p l e
  # Control 1: each store pattern matches its own expected line, and none matches
  # another store's line.
  S2_L_APPLE='<a id="store-apple" class="button prominent" href="https://apps.apple.com/app/id1234567890">Ferry for iPhone, iPad and Mac</a>'
  S2_L_GOOGLE='<a id="store-google" class="button prominent" href="https://play.google.com/store/apps/details?id=com.indiagram.ferry">Ferry for Android on Google Play</a>'
  S2_L_MS='<a id="store-microsoft" class="button prominent" href="https://apps.microsoft.com/detail/ABCDEFGHIJKL">Ferry for Windows on Microsoft Store</a>'
  for t in "$S2_APPLE|$S2_L_APPLE|1" "$S2_GOOGLE|$S2_L_GOOGLE|1" "$S2_MS|$S2_L_MS|1" "$S2_APPLE|$S2_L_GOOGLE|0" "$S2_GOOGLE|$S2_L_MS|0" "$S2_MS|$S2_L_APPLE|0"; do
    IFS='|' read -r p l e <<< "$t"
    n=$(printf '%s\n' "$l" | command grep -cE "$p" || true)
    test "$n" -eq "$e" || { red "control: a store pattern counted $n (expected $e) on: $l"; return 1; }
  done
  # Control 2: a clean synthetic page (the three anchors) prints nothing; and each
  # of these plants prints a problem naming what it broke: an anchor deleted (one
  # per store), the withdrawn TestFlight button put back in the App Store's place
  # (its old URL, id and label), a placeholder href that is no store URL, the word
  # in a comment, and a store anchor served twice.
  printf '%s\n' '<main>' "$S2_L_APPLE" "$S2_L_GOOGLE" "$S2_L_MS" '</main>' > "$TMP/s2-clean.html"
  out=$(s2_check "$TMP/s2-clean.html")
  [ -z "$out" ] || { red "control: the clean synthetic page printed a problem: $(echo $out)"; return 1; }
  for t in 'store-apple|App Store anchor' 'store-google|Google Play anchor' 'store-microsoft|Microsoft Store anchor'; do
    command grep -vF "id=\"${t%%|*}\"" "$TMP/s2-clean.html" > "$TMP/s2-nostore.html"
    out=$(s2_check "$TMP/s2-nostore.html")
    printf '%s\n' "$out" | command grep -qF "${t#*|}" \
      || { red "control: deleting ${t%%|*} was not seen (got: '$(echo $out)')"; return 1; }
  done
  command grep -vF 'id="store-apple"' "$TMP/s2-clean.html" > "$TMP/s2-oldbutton.html"
  printf '%s\n' '<a id="get-testflight" class="button prominent" href="https://apps.apple.com/app/testflight/id899247664">Get TestFlight</a>' >> "$TMP/s2-oldbutton.html"
  out=$(s2_check "$TMP/s2-oldbutton.html")
  printf '%s\n' "$out" | command grep -qF "'testflight' in any case" \
    || { red "control: the withdrawn Get TestFlight button put back was not seen (got: '$(echo $out)')"; return 1; }
  printf '%s\n' "$out" | command grep -qF 'App Store anchor' \
    || { red "control: the TestFlight button in place of the App Store link was not seen as a missing App Store anchor (got: '$(echo $out)')"; return 1; }
  sed 's|href="https://apps.apple.com/app/id1234567890"|href="#STORE-URL-appstore"|' "$TMP/s2-clean.html" > "$TMP/s2-placeholder.html"
  out=$(s2_check "$TMP/s2-placeholder.html")
  printf '%s\n' "$out" | command grep -qF 'App Store anchor' \
    || { red "control: a placeholder href in place of the App Store URL was not seen (got: '$(echo $out)')"; return 1; }
  # The App Store and Microsoft Store hrefs carry no query and no fragment: a campaign token
  # (?pt=, ?ct=) or a #fragment would be a new datum leaving the page on the click. Play's href
  # keeps its own ?id= (S-16 pins it exactly).
  for t in 's|id1234567890"|id1234567890?pt=1\&ct=invite"|;App Store anchor' 's|id1234567890"|id1234567890#frag"|;App Store anchor' 's|detail/ABCDEFGHIJKL"|detail/ABCDEFGHIJKL?cid=x"|;Microsoft Store anchor' 's|detail/ABCDEFGHIJKL"|detail/ABCDEFGHIJKL#frag"|;Microsoft Store anchor'; do
    sed "${t%%;*}" "$TMP/s2-clean.html" > "$TMP/s2-tracked.html"
    out=$(s2_check "$TMP/s2-tracked.html")
    printf '%s\n' "$out" | command grep -qF "${t#*;}" \
      || { red "control: a store href with a query or a fragment was not seen (${t%%;*}; got: '$(echo $out)')"; return 1; }
  done
  # The store-apple anchor may carry an aria-label: the link text names the devices, the label names the store too.
  sed 's|">Ferry for iPhone, iPad and Mac</a>|" aria-label="Ferry for iPhone, iPad and Mac on the App Store">Ferry for iPhone, iPad and Mac</a>|' "$TMP/s2-clean.html" > "$TMP/s2-aria.html"
  out=$(s2_check "$TMP/s2-aria.html")
  [ -z "$out" ] || { red "control: the App Store anchor with an aria-label printed a problem: $(echo $out)"; return 1; }
  cp "$TMP/s2-clean.html" "$TMP/s2-commented.html"
  printf '%s\n' '<!-- Get it from TestFlight -->' >> "$TMP/s2-commented.html"
  out=$(s2_check "$TMP/s2-commented.html")
  printf '%s\n' "$out" | command grep -qF "'testflight' in any case" \
    || { red "control: the word TestFlight inside an HTML comment was not seen (got: '$(echo $out)')"; return 1; }
  cp "$TMP/s2-clean.html" "$TMP/s2-twice.html"
  printf '%s\n' "$S2_L_MS" >> "$TMP/s2-twice.html"
  out=$(s2_check "$TMP/s2-twice.html")
  printf '%s\n' "$out" | command grep -qF 'Microsoft Store anchor' \
    || { red "control: a store anchor served twice was not seen (got: '$(echo $out)')"; return 1; }
  # Control 3: the same page with a join-shaped href planted INSIDE AN HTML
  # COMMENT must print both the join line and the get-ferry line — the shape
  # strip_html dropped, seen here because s2_check reads raw bytes.
  cp "$TMP/s2-clean.html" "$TMP/s2-planted.html"
  printf '%s\n' '<!-- <a id="get-ferry" class="button prominent" href="https://testflight.apple.com/join/W6gEGfAC">Get Ferry</a> -->' >> "$TMP/s2-planted.html"
  out=$(s2_check "$TMP/s2-planted.html")
  printf '%s\n' "$out" | command grep -qF 'testflight.apple.com/join' \
    || { red "control: a planted join-shaped href inside an HTML comment was not seen (got: '$(echo $out)')"; return 1; }
  printf '%s\n' "$out" | command grep -qF 'get-ferry' \
    || { red "control: a planted id=get-ferry inside an HTML comment was not seen (got: '$(echo $out)')"; return 1; }
  echo "    control ok (each store pattern matches its own line and no other; a clean page prints nothing; each anchor deleted, a store anchor twice, a placeholder href, a query or a fragment on the App Store or Microsoft href, an aria-label on the App Store anchor passing, the TestFlight button put back and the word in a comment each print; a COMMENTED-OUT join link still prints)"
  for f in index.html 404.html i/index.html o/index.html; do
    test -f "$f" || { red "no $f — S-2 names its files, and a missing one is a red, never a skip"; rc=1; continue; }
    out=$(s2_check "$f")
    if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; rc=1; fi
  done
  test "$rc" -eq 0 || return 1
  echo "S-2 GREEN (four served copies, raw bytes: the App Store, Google Play and Microsoft Store anchors once each; zero testflight.apple.com/join, zero id=\"get-ferry\", zero 'testflight' in any case, no token, no _blank)"
}

# ---------------------------------------------------------------------------
# S-3 — the preview card (§ 6): the seven og: tags' exact values; og.png present,
# 1200 × 630, < 300 000 bytes, and THAT drawing (four pixels through a BMP).
# Geometry: side 630 centred in 1200 (x offset 285): ground at (0,0) and
# (600,100); hull at (600,368); the upper wave at (600,454) — 06-UI-SPEC § 6.
s3() {
  local rc=0 n pair p v w h sz out line bad x y rest got exp host
  # Control 1: the tag pattern matches its expected line.
  n=$(printf '%s\n' '<meta property="og:title" content="Ferry">' | command grep -cF 'property="og:title" content="Ferry"' || true)
  test "$n" -eq 1 || { red "control: the og:title pattern did not match its own line ($n)"; return 1; }
  # Control 2: the pixel reader on V-18's solid-blue 40 px bitmap reports the
  # ground at (0,0) and FAILS the two white checks (scaled into the 40 px square).
  python3 -c "$BLANK_BMP" "$TMP/blank40.bmp"
  out=$(python3 -c "$PX_VERIFY" "$TMP/blank40.bmp" 0,0,1B5E9E 20,10,FFFFFF 20,30,FFFFFF)
  n=$(printf '%s\n' "$out" | command grep -c 'expected' || true)
  { printf '%s\n' "$out" | command grep -qx '0,0,#1B5E9E' && test "$n" -eq 2; } \
    || { red "control: the pixel reader did not fail on a solid blue image (got: $(echo $out))"; return 1; }
  echo "    control ok (og:title pattern matches; solid blue 40 px: $(printf '%s\n' "$out" | tr '\n' ';'))"
  # The host is this repository's own CNAME, so each copy of the site pins its own domain
  # (the second site's copy names its domain; ferry-site's names <old>).
  host=$(tr -d '[:space:]' < CNAME 2>/dev/null || true)
  case "$host" in *.*) ;; *) red "no host in CNAME (got '$host'): the og: tags name the CNAME's host"; return 1 ;; esac
  for pair in 'og:title|Ferry' "og:description|$THE_SENTENCE" "og:image|https://$host/og.png" 'og:image:width|1200' 'og:image:height|630' "og:url|https://$host/" 'og:type|website'; do
    p=${pair%%|*}; v=${pair#*|}
    n=$(strip_html index.html | command grep -cF "property=\"$p\" content=\"$v\"" || true)
    test "$n" -eq 1 || { red "$p = \"$v\" sites = $n (expected exactly 1)"; rc=1; }
  done
  test -f og.png || { red "no og.png (§ 6: rendered by scripts/icon/render-icon.swift's third output, copied here)"; return 1; }
  w=$(sips -g pixelWidth og.png 2>/dev/null | awk '/pixelWidth/{print $2}')
  h=$(sips -g pixelHeight og.png 2>/dev/null | awk '/pixelHeight/{print $2}')
  [ "$w" = 1200 ] && [ "$h" = 630 ] || { red "og.png is ${w}x${h}, expected 1200x630"; rc=1; }
  sz=$(stat -f%z og.png)
  test "$sz" -lt 300000 || { red "og.png is $sz bytes (expected < 300000 — WhatsApp compresses above ~300 KB)"; rc=1; }
  sips -s format bmp og.png --out "$TMP/og.bmp" >/dev/null 2>&1 || { red "sips could not convert og.png to BMP"; return 1; }
  out=$(python3 -c "$PX_VERIFY" "$TMP/og.bmp" 0,0,1B5E9E 600,100,1B5E9E 600,368,FFFFFF 600,454,FFFFFF)
  echo "    og.png pixels (x,y,#RRGGBB; ground, ground, hull, wave): $(printf '%s\n' "$out" | tr '\n' ' ')"
  bad=$(printf '%s\n' "$out" | command grep 'expected' || true)
  if [ -n "$bad" ]; then
    # red() must run in this shell (FAILED lives here) — never behind a pipe.
    while IFS= read -r line; do
      x=${line%%,*}; rest=${line#*,}; y=${rest%%,*}; rest=${rest#*,}; got=${rest%% *}; exp=${rest##* }
      red "og.png pixel ($x,$y) is $got, expected $exp — the image is not render-icon's drawing at side 630 centred"
    done <<< "$bad"; rc=1
  fi
  test "$rc" -eq 0 || return 1
  echo "S-3 GREEN (seven og: tags exact; og.png ${w}x${h}, $sz bytes; ground/hull/wave pixels as drawn)"
}

# ---------------------------------------------------------------------------
# S-4 — the fragment fallback is GONE, and what is left of the invite-only set
# (§ 5.1, § 5.5; D-14, 2026-09-15). INVERTED: the anchor, the hash read and the
# href write came off all four copies, so the two counts this gate used to hold
# at one and two are now zero, and the absence clauses read `raw` — a
# commented-out ferry:// href is still served. What survives unchanged: the
# invite-only display rules (now #invite and #again), the path switch that turns
# them on under /i/ (D-14 keeps line 67), and the refusal of visibility/opacity
# hiding.
S4_ANCHOR='<a[^>]*id="open-ferry"[^>]*href="ferry://i"[^>]*>Already have Ferry\? Open it</a>'
S4_NONE='#invite, #again \{ display: none; \}'
S4_BLOCK='body\.is-invite #invite, body\.is-invite #again \{ display: block; \}'
s4() {
  local rc=0 s r n
  # Controls: the net still recognises the fallback it now forbids (the anchor
  # shape, and a ferry:// href on a $TMP copy); both rule patterns match their
  # expected lines; and a rule that still carries #open-ferry counts 0 — the net
  # sees the fallback coming BACK into the invite-only set.
  n=$(printf '%s\n' '<a id="open-ferry" class="button secondary" href="ferry://i">Already have Ferry? Open it</a>' | command grep -cE "$S4_ANCHOR" || true)
  test "$n" -eq 1 || { red "control: the fallback anchor pattern did not match the line it forbids ($n)"; return 1; }
  printf '%s\n' '<main>' "    if (open && location.hash) { open.href = 'ferry://i' + location.hash; }" '</main>' > "$TMP/s4-fallback-back.html"
  n=$(command grep -c 'ferry://' "$TMP/s4-fallback-back.html" || true)
  test "$n" -eq 1 || { red "control: a re-added ferry:// href was not counted on a \$TMP copy ($n) — the zero clause below could not red"; return 1; }
  n=$(printf '%s\n' '    #invite, #again { display: none; }' | command grep -cE "$S4_NONE" || true)
  test "$n" -eq 1 || { red "control: the invite-only rule pattern did not match its own line ($n)"; return 1; }
  n=$(printf '%s\n' '    body.is-invite #invite, body.is-invite #again { display: block; }' | command grep -cE "$S4_BLOCK" || true)
  test "$n" -eq 1 || { red "control: the invite rule pattern did not match its own line ($n)"; return 1; }
  printf '%s\n' '    #invite, #again, #open-ferry { display: none; }' > "$TMP/s4-in-the-set.css"
  n=$(command grep -cE "$S4_NONE" "$TMP/s4-in-the-set.css" || true)
  test "$n" -eq 0 || { red "control: the invite-only net did not notice #open-ferry back in the set ($n)"; return 1; }
  echo "    control ok (the forbidden anchor and a re-added ferry:// href are both seen on \$TMP copies; both rule patterns match their lines; a rule carrying #open-ferry counts 0)"
  s=$(strip_html index.html)
  r=$(raw index.html)
  n=$(printf '%s\n' "$r" | command grep -c 'ferry://' || true)
  test "$n" -eq 0 || { red "ferry:// sites = $n in the raw bytes (expected 0 — the fallback anchor, the hash read and the href write all came off: D-14)"; rc=1; }
  n=$(printf '%s\n' "$r" | command grep -cE "$S4_ANCHOR" || true)
  test "$n" -eq 0 || { red "'Already have Ferry? Open it' anchor (id=open-ferry, href=ferry://i) = $n in the raw bytes (expected 0)"; rc=1; }
  n=$(printf '%s\n' "$r" | command grep -cF 'id="open-ferry"' || true)
  test "$n" -eq 0 || { red "$n 'id=\"open-ferry\"' in the raw bytes (expected 0 — the id goes with the anchor and its CSS)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cE "$S4_NONE" || true)
  test "$n" -eq 1 || { red "the invite-only rule '#invite, #again { display: none; }' = $n (expected exactly 1, written exactly so — #open-ferry is out of the set)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cE "$S4_BLOCK" || true)
  test "$n" -eq 1 || { red "the invite rule 'body.is-invite #invite, body.is-invite #again { display: block; }' = $n (expected exactly 1)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF "location.pathname.indexOf('/i/') === 0" || true)
  test "$n" -eq 1 || { red "the path switch location.pathname.indexOf('/i/') === 0 = $n (expected exactly 1 — the invite card and the re-tap line still switch on /i/)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cE 'visibility: *hidden|opacity: *0' || true)
  test "$n" -eq 0 || { red "$n visibility:hidden/opacity:0 — hidden things are display:none (out of the accessibility tree)"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-4 GREEN (no ferry:// and no fallback anchor in the raw bytes; the invite-only set is #invite and #again, switched by the path prefix; nothing hidden by visibility or opacity)"
}

# ---------------------------------------------------------------------------
# S-5 — the fragment never leaves, because the page never reads it (§ 5.8;
# D-14, 2026-09-15). INVERTED: location.hash is now expected ZERO times, in the
# RAW bytes — the fallback that read it came off the page, and a commented-out
# read would still be served. Unchanged, and the reason this gate keeps its
# name: zero request patterns, one inline script, nothing that decodes, splits,
# inspects or logs, and the no-referrer meta.
s5() {
  local rc=0 s r n pat fn
  # Controls: the shapes the gate exists to refuse are seen.
  n=$(printf '%s\n' 'x=fetch("a")' | command grep -cF 'fetch(' || true)
  test "$n" -eq 1 || { red "control: 'fetch(' not seen in x=fetch(\"a\") ($n)"; return 1; }
  n=$(printf '%s\n' "open.href = 'ferry://i' + decodeURIComponent(location.hash)" | command grep -cF 'decodeURIComponent' || true)
  test "$n" -eq 1 || { red "control: decodeURIComponent not seen on the decoding line ($n)"; return 1; }
  printf '%s\n' "    if (open && location.hash) { open.href = 'ferry://i' + location.hash; }" > "$TMP/s5-hash-back.js"
  n=$(command grep -c 'location.hash' "$TMP/s5-hash-back.js" || true)
  test "$n" -eq 1 || { red "control: a re-added hash read was not counted on a \$TMP copy ($n) — the zero clause below could not red"; return 1; }
  echo "    control ok (fetch( and decodeURIComponent(location.hash) are each seen once; a re-added hash read counts 1 on a \$TMP copy)"
  s=$(strip_html index.html)
  r=$(raw index.html)
  for pat in "${REQUEST_PATTERNS[@]}"; do
    n=$(printf '%s\n' "$s" | command grep -cF "$pat" || true)
    test "$n" -eq 0 || { red "$n '$pat' — the page makes no request and reads nothing but its path and hash"; rc=1; }
  done
  n=$(printf '%s\n' "$s" | command grep -c '<script' || true)
  test "$n" -eq 1 || { red "script blocks = $n (expected exactly 1, inline)"; rc=1; }
  n=$(printf '%s\n' "$r" | command grep -c 'location.hash' || true)
  test "$n" -eq 0 || { red "location.hash sites = $n in the raw bytes (expected 0 — the page does not read the fragment at all: D-14; a commented-out read is still served)"; rc=1; }
  for fn in decodeURIComponent 'split(' 'substring(' 'slice(' 'replace(' 'match(' 'console.'; do
    n=$(printf '%s\n' "$s" | command grep -cF "$fn" || true)
    test "$n" -eq 0 || { red "$n '$fn' in the page — nothing parses, inspects or logs the fragment"; rc=1; }
  done
  n=$(printf '%s\n' "$s" | command grep -cF '<meta name="referrer" content="no-referrer">' || true)
  test "$n" -eq 1 || { red "referrer no-referrer meta = $n (expected 1)"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-5 GREEN (zero requests; one inline script; location.hash zero times in the raw bytes; nothing parses or logs; no-referrer)"
}

# ---------------------------------------------------------------------------
# S-6 — every sentence is the contract's (§ 7.1) and the never list holds over
# visible text and content= values (§ 7.2).
THE_SENTENCE='Connect two devices, yours or a friend'"'"'s, and send messages, photos and files straight between them.'
s6() {
  local rc=0 t n str
  # Control 1: the never list sees `relay` and `path` on a line (one line = 1).
  printf '%s\n' '<p>the relay path</p>' > "$TMP/never.html"
  n=$(page_text "$TMP/never.html" | command grep -cEi "$NEVER_REGEX" || true)
  test "$n" -eq 1 || { red "control: the never list did not see 'the relay path' ($n; two hits on one line count as 1 line)"; return 1; }
  # Control 2: a synthetic page with the sentence three times counts 3; with
  # its #what deleted the "exactly 3" check must red (count 2).
  printf '%s\n' "<meta name=\"description\" content=\"$THE_SENTENCE\">" \
    "<meta property=\"og:description\" content=\"$THE_SENTENCE\">" \
    "<p id=\"what\">$THE_SENTENCE</p>" > "$TMP/three.html"
  n=$(page_text "$TMP/three.html" | command grep -cF "$THE_SENTENCE" || true)
  test "$n" -eq 3 || { red "control: the synthetic three-sentence page counts $n (expected 3)"; return 1; }
  command grep -v 'id="what"' "$TMP/three.html" > "$TMP/two.html"
  n=$(page_text "$TMP/two.html" | command grep -cF "$THE_SENTENCE" || true)
  test "$n" -eq 2 || { red "control: deleting #what left the count at $n (expected 2 — the exactly-3 check could not red)"; return 1; }
  # Control 3: the voice list sees the two sentences that left the page (TestFlight, private
  # testing), one line each, still sees "App Store" and "Download" labels (the list is not
  # loosened), and passes the three store labels, which name the device and the store without them.
  printf '%s\n' "<p>Ferry is in private testing through Apple's TestFlight app.</p>" '<p>Ferry for Android is in private testing on Google Play.</p>' > "$TMP/voice-bad.html"
  n=$(page_text "$TMP/voice-bad.html" | command grep -cEi "$VOICE_REGEX" || true)
  test "$n" -eq 2 || { red "control: the voice list counted $n on the two withdrawn sentences (expected 2)"; return 1; }
  printf '%s\n' '<p>Get it on the App Store</p>' '<p>Download Ferry</p>' > "$TMP/voice-store.html"
  n=$(page_text "$TMP/voice-store.html" | command grep -cEi "$VOICE_REGEX" || true)
  test "$n" -eq 2 || { red "control: the voice list counted $n on 'App Store' and 'Download' labels (expected 2 — they stay outside the voice)"; return 1; }
  printf '%s\n' '<p>Ferry for iPhone, iPad and Mac</p>' '<p>Ferry for Android on Google Play</p>' '<p>Ferry for Windows on Microsoft Store</p>' > "$TMP/voice-ok.html"
  n=$(page_text "$TMP/voice-ok.html" | command grep -cEi "$VOICE_REGEX|$NEVER_REGEX" || true)
  test "$n" -eq 0 || { red "control: the three store labels reded the voice or never list ($n)"; return 1; }
  echo "    control ok (never list sees 'the relay path'; the sentence counts 3, then 2 with #what deleted; the voice list sees TestFlight and private testing, still sees App Store and Download, and passes the three store labels)"
  t=$(page_text index.html)
  for str in "$THE_SENTENCE" 'Someone invited you to connect your device to theirs on Ferry.' 'Then go back to the message and tap the invite link again. That'"'"'s what pairs you.' 'Made by'; do
    n=$(printf '%s\n' "$t" | command grep -cF "$str" || true)
    test "$n" -ge 1 || { red "sentence missing from the page: \"$str\""; rc=1; }
  done
  n=$(printf '%s\n' "$t" | command grep -cF "$THE_SENTENCE" || true)
  test "$n" -eq 3 || { red "the one sentence appears $n times (expected exactly 3: #what, description, og:description)"; rc=1; }
  n=$(printf '%s\n' "$t" | command grep -cEi "$NEVER_REGEX" || true)
  test "$n" -eq 0 || { red "$n never-list hit(s) in the page's visible text / content= values"; rc=1; }
  n=$(printf '%s\n' "$t" | command grep -cEi "$VOICE_REGEX" || true)
  test "$n" -eq 0 || { red "$n word(s) outside the page's voice (beta/build/version/install/download/app store/expire/testflight/private testing) — § 7.1"; rc=1; }
  n=$(command grep -c '<html lang="en">' index.html || true)
  test "$n" -eq 1 || { red "html lang=en = $n"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-6 GREEN (the four strings present, the one sentence ×3, never list 0, voice list 0 including testflight and private testing, lang=en)"
}

# ---------------------------------------------------------------------------
# S-7 — the AASA (§ 5.1): valid JSON, one detail block, the app id, components
# exactly ['/i/*', '/o/*']. s7_check prints problem lines (no RED prefix).
S7_PY='
import json, sys
j = json.load(open(sys.argv[1]))
d = j["applinks"]["details"]
if len(d) != 1:
    print("AASA details has %d blocks (expected exactly 1)" % len(d)); sys.exit(0)
if d[0].get("appIDs") != ["G5H628C6WR.com.indiagram.ferry"]:
    print("AASA appIDs are %r (expected exactly [%r])" % (d[0].get("appIDs"), "G5H628C6WR.com.indiagram.ferry"))
c = [x.get("/") for x in d[0].get("components", [])]
if c != ["/i/*", "/o/*"]:
    print("AASA components are %r (expected exactly [%r, %r] — P6-D-11: every v0.2 path before the first upload)" % (c, "/i/*", "/o/*"))
'
s7_check() { python3 -c "$S7_PY" "$1"; }
s7() {
  local rc=0 A=.well-known/apple-app-site-association out line
  # Controls on synthetic JSON: the good shape prints nothing; /o/* removed
  # reds; a third component reds.
  printf '%s\n' '{"applinks":{"details":[{"appIDs":["G5H628C6WR.com.indiagram.ferry"],"components":[{"/":"/i/*"},{"/":"/o/*"}]}]}}' > "$TMP/aasa-good.json"
  printf '%s\n' '{"applinks":{"details":[{"appIDs":["G5H628C6WR.com.indiagram.ferry"],"components":[{"/":"/i/*"}]}]}}' > "$TMP/aasa-no-o.json"
  printf '%s\n' '{"applinks":{"details":[{"appIDs":["G5H628C6WR.com.indiagram.ferry"],"components":[{"/":"/i/*"},{"/":"/o/*"},{"/":"/x/*"}]}]}}' > "$TMP/aasa-third.json"
  out=$(s7_check "$TMP/aasa-good.json"); [ -z "$out" ] || { red "control: the good AASA shape printed a problem: $out"; return 1; }
  out=$(s7_check "$TMP/aasa-no-o.json"); printf '%s\n' "$out" | command grep -q "components are \['/i/\*'\]" || { red "control: /o/* removed was not noticed (got: '$out')"; return 1; }
  out=$(s7_check "$TMP/aasa-third.json"); printf '%s\n' "$out" | command grep -q "components are \['/i/\*', '/o/\*', '/x/\*'\]" || { red "control: a third component was not noticed (got: '$out')"; return 1; }
  echo "    control ok (good shape silent; /o/* removed reds; a third component reds)"
  test -f "$A" || { red "no $A"; return 1; }
  python3 -m json.tool "$A" >/dev/null 2>&1 || { red "$A is not valid JSON"; return 1; }
  out=$(s7_check "$A")
  if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; rc=1; fi
  test "$rc" -eq 0 || return 1
  echo "S-7 GREEN (AASA: one detail, G5H628C6WR.com.indiagram.ferry, components ['/i/*', '/o/*'])"
}

# ---------------------------------------------------------------------------
# S-8 — Harbor's tokens and scale (§ 2–4).
s8() {
  local rc=0 s n kv k v bad pat
  # Controls: the weight net prints 700; the scale net prints 28px.
  bad=$(printf 'font-weight: 700\n' | command grep -oE 'font-weight: *[0-9]+' | command grep -vE ': *(400|600)$' || true)
  [ "$bad" = "font-weight: 700" ] || { red "control: the weight net did not print 'font-weight: 700' (got '$bad')"; return 1; }
  bad=$(printf 'padding: 0 28px;\n' | command grep -oE '(padding|gap|margin)(-[a-z]+)?: *[^;]+' | command grep -oE '[0-9]+px' | command grep -vE '^(0|4|8|16|24|32|48|64)px$' || true)
  [ "$bad" = "28px" ] || { red "control: the scale net did not see 28px (got '$bad')"; return 1; }
  echo "    control ok (weight net prints 700; scale net prints 28px)"
  s=$(strip_html index.html)
  for kv in 'bg|F2F3F6' 'surface|FFFFFF' 'ink|0E1C2A' 'muted|525C67' 'accent|1B5E9E' 'on-accent|FFFFFF' 'bg|000000' 'surface|161C24' 'ink|F2F4F7' 'muted|A9ABAD' 'accent|5B9BE0' 'on-accent|161C24'; do
    k=${kv%%|*}; v=${kv#*|}
    n=$(printf '%s\n' "$s" | command grep -cE -- "--$k: *#$v\b" || true)
    test "$n" -eq 1 || { red "--$k: #$v = $n (expected exactly 1 — Harbor's value, § 4)"; rc=1; }
  done
  n=$(printf '%s\n' "$s" | command grep -oE '#[0-9A-Fa-f]{3,8}\b' | command grep -c . || true)
  test "$n" -eq 18 || { red "hex colour literals = $n (expected exactly 18: the 12 variable values, the SVG's #1B5E9E ground and three #FFFFFF fills/stroke, the 2 theme-colors) — a new hex is a colour outside Harbor"; rc=1; }
  bad=$(printf '%s\n' "$s" | command grep -oE 'font-weight: *[0-9]+' | command grep -vE ': *(400|600)$' || true)
  [ -z "$bad" ] || { red "font-weight outside {400, 600}: $(printf '%s' "$bad" | tr '\n' ' ')"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cE 'font-weight: *600' || true)
  test "$n" -ge 1 || { red "no font-weight: 600 (the title and the buttons)"; rc=1; }
  bad=$(printf '%s\n' "$s" | command grep -oE 'font-size: *[0-9.]+(px|rem|em|%)' | command grep -vE ': *(17px|2rem|1rem|0\.882rem)$' || true)
  [ -z "$bad" ] || { red "font-size outside {17px, 2rem, 1rem, 0.882rem}: $(printf '%s' "$bad" | tr '\n' ' ')"; rc=1; }
  for v in 2rem 1rem 0.882rem; do
    n=$(printf '%s\n' "$s" | command grep -cE "font-size: *$v" || true)
    test "$n" -ge 1 || { red "font-size: $v absent (the three sizes, § 3)"; rc=1; }
  done
  n=$(printf '%s\n' "$s" | command grep -cF 'font: -apple-system-body' || true)
  test "$n" -eq 1 || { red "font: -apple-system-body = $n (expected 1 — Dynamic Type, § 3)"; rc=1; }
  bad=$(printf '%s\n' "$s" | command grep -oE '(padding|gap|margin)(-[a-z]+)?: *[^;]+' | command grep -oE '[0-9]+px' | command grep -vE '^(0|4|8|16|24|32|48|64)px$' || true)
  [ -z "$bad" ] || { red "spacing numerals off the scale: $(printf '%s' "$bad" | tr '\n' ' ')"; rc=1; }
  for pat in 'animation' 'transition' 'outline: *none' 'outline: *0' 'maximum-scale' 'user-scalable' 'text-transform' 'font-style: *italic' 'text-shadow' 'box-shadow' 'nowrap'; do
    n=$(printf '%s\n' "$s" | command grep -cE "$pat" || true)
    test "$n" -eq 0 || { red "$n '$pat' (§ 5.8, § 8, § 3)"; rc=1; }
  done
  test "$rc" -eq 0 || return 1
  echo "S-8 GREEN (Harbor's twelve values, 18 hex literals, weights {400,600}, three rem sizes over -apple-system-body, spacing on the scale, nothing animated or shadowed)"
}

# ---------------------------------------------------------------------------
# S-9 — the tile is render-icon.swift's drawing (§ 5.6).
s9() {
  local rc=0 s n pat
  n=$(printf '%s\n' '<path d="M184.32 737.28H839.68"/>' | command grep -cF 'M184.32 737.28H839.68' || true)
  test "$n" -eq 1 || { red "control: the wave pattern did not match its own line ($n)"; return 1; }
  echo "    control ok (the wave path pattern matches its line)"
  s=$(strip_html index.html)
  for pat in '<div id="tile" aria-hidden="true">' 'viewBox="0 0 1024 1024"' '<rect width="1024" height="1024" fill="#1B5E9E"/>' 'stroke-width="42.67"' 'M184.32 737.28H839.68' 'M184.32 860.16H839.68' 'points="184.32,491.52 839.68,491.52 778.24,614.4 245.76,614.4"'; do
    n=$(printf '%s\n' "$s" | command grep -cF "$pat" || true)
    test "$n" -eq 1 || { red "tile: '$pat' = $n (expected exactly 1 — render-icon.swift's numbers, § 5.6)"; rc=1; }
  done
  for pat in 'linearGradient' 'radialGradient' 'opacity=' '<img'; do
    n=$(printf '%s\n' "$s" | command grep -cF "$pat" || true)
    test "$n" -eq 0 || { red "tile: $n '$pat' — the icon is flat, one drawing, inline"; rc=1; }
  done
  n=$(printf '%s\n' "$s" | command grep -c '<svg' || true)
  test "$n" -eq 1 || { red "svg elements = $n (expected exactly 1)"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-9 GREEN (the tile is render-icon's drawing: 1024 viewBox, flat #1B5E9E, waves 737.28/860.16, stroke 42.67, no gradient)"
}

# ---------------------------------------------------------------------------
# S-10 — privacy/index.html (P6-D-20): the three sentences verbatim, in Ferry's
# voice, loading nothing, under index.html's own <style> block, linked from
# the landing page's footer. Its URL is the value of BETA_APP_PRIVACY_URL.
# The record paragraph is WITHDRAWN (2026-10-03): the public app keeps no record
# and has no "Send a report" (testing builds only), so the page must not say it
# does. PRIVACY_WITHDRAWN_REGEX finds it, or a rewording of it, in the visible text.
# Sentence 1 reworded 2026-10-14 (Ferry 10.2.18's website stop): the App Store label declares one
# Device ID, the ID Tailscale's servers see, so the page says indiagram is who collects nothing.
# REWRITTEN 2026-12-06 (Ferry issue #1002, Phase 14 plan 06 task 2). The three sentences became
# fifteen, and two of the old three were RETRACTED rather than reworded: the page used to say
# "Ferry has no account and no server of its own", and Ferry does run servers -- its own relays,
# which see each phone's IP address and relay key. The developer approved the new text first-hand,
# and this gate now asserts THAT text, sentence by sentence, so the gate and the approved words
# cannot drift apart. The source of truth is the approved text itself, identified by its digest
# rather than by where it lives: sha256
# 1635b8862a5ed523a40fea8d9db67b5ba8a586d21f02966327292c4f95e7d773, 1759 bytes, 15 lines;
# these strings are copied from it byte for byte. Ferry's own plan 06 task 3 checks the same
# fifteen against the LIVE page; this gate catches a local edit before it is ever deployed.
PRIVACY_SENTENCES=(
  "Ferry has no account and no sign-in."
  "What you share goes from your device to the person you chose, encrypted on the way. If their device is away, it waits on your device until both of you are in Ferry; Ferry's servers never hold it."
  "Apart from this website, the only servers Ferry runs are its own relays."
  "Each device's engine connects to a relay as soon as it starts, not only when a direct connection to a friend fails."
  "When two phones cannot connect to each other directly, a relay passes the encrypted data along between them."
  "A relay cannot read what it passes along, because only the two phones hold the keys."
  "While a connection lasts, a relay sees the IP address and the relay key of each phone, when it connects and how much it sends."
  "The relays write no logs, and store no IP address, relay key or timing. They keep nothing."
  "The doorbell, a quiet ring on Ferry's own relay machines that tells a person something is waiting or tells a sender their friend is back, sees each phone's push token, the timing of each ring and the sender's IP address; it keeps none of it, with no token at rest, no message content and no log of who rang whom."
  "On Windows, where Ferry stays open and asks nothing, the app keeps one quiet connection to its relay so the doorbell can ring it at any time."
  "The relays run in the United States, on servers rented from a hosting provider."
  "Like any network operator, the hosting provider can see which IP addresses exchange traffic with those servers, when and how much, but it cannot read the data."
  "Our hosting company, Akamai, may keep its own records of connections to our servers, usually for up to 90 days, for security and billing."
  "Ferry has no analytics, no ads and no tracking."
  "This page loads nothing from anywhere else."
)
PRIVACY_WITHDRAWN='Ferry keeps a short record on your phone of what it did, so you can send a report if something goes wrong. You choose when to send it and who gets it. It says what Ferry did and when, with names taken out, and it never includes your photos or files.'
PRIVACY_WITHDRAWN_REGEX='short record|send a report|record on your phone'
# The never list on the privacy page applies to every word OUTSIDE the approved sentences. The
# sentences themselves say relay, relay key, push token and log, because #1002 exists to disclose
# exactly that and the developer approved those words; any OTHER prose on the page is still held to
# the whole list, so nothing is loosened for text nobody approved. The controls and the verdict call
# this one function, as S-17's s17_check does, so the controls run the very code the verdict runs.
privacy_never_count() {
  local rest=$1 str
  for str in "${PRIVACY_SENTENCES[@]}"; do
    rest=${rest//"$str"/ }
  done
  printf '%s\n' "$rest" | command grep -cEi "$NEVER_REGEX" || true
}
s10() {
  local rc=0 t s n str pat P=privacy/index.html
  # Controls on a synthetic privacy page: the first approved sentence deleted must red the
  # sentence check; the approved sentences together must NOT red the never list (that exemption
  # is this gate's 2026-12-06 change, asserted here so a later edit cannot silently undo it);
  # a stray paragraph outside them must red it; the withdrawn paragraph put back must red the
  # withdrawn check.
  : > "$TMP/privacy-good.html"
  for str in "${PRIVACY_SENTENCES[@]}"; do printf '<p>%s</p>\n' "$str" >> "$TMP/privacy-good.html"; done
  n=$(page_text "$TMP/privacy-good.html" | command grep -cEi "$PRIVACY_WITHDRAWN_REGEX" || true)
  test "$n" -eq 0 || { red "control: the synthetic privacy page already carries the withdrawn paragraph ($n)"; return 1; }
  cp "$TMP/privacy-good.html" "$TMP/privacy-withdrawn.html"
  printf '<p>%s</p>\n' "$PRIVACY_WITHDRAWN" >> "$TMP/privacy-withdrawn.html"
  n=$(page_text "$TMP/privacy-withdrawn.html" | command grep -cEi "$PRIVACY_WITHDRAWN_REGEX" || true)
  test "$n" -ge 1 || { red "control: the withdrawn check did not see the record paragraph put back ($n)"; return 1; }
  t=$(page_text "$TMP/privacy-good.html")
  for str in "${PRIVACY_SENTENCES[@]}"; do
    n=$(printf '%s\n' "$t" | command grep -cF "$str" || true)
    test "$n" -ge 1 || { red "control: the synthetic privacy page does not carry \"$str\""; return 1; }
  done
  command grep -vF "${PRIVACY_SENTENCES[0]}" "$TMP/privacy-good.html" > "$TMP/privacy-minus-1.html"
  n=$(page_text "$TMP/privacy-minus-1.html" | command grep -cF "${PRIVACY_SENTENCES[0]}" || true)
  test "$n" -eq 0 || { red "control: deleting the first approved sentence left it findable ($n)"; return 1; }
  n=$(privacy_never_count "$t")
  test "$n" -eq 0 || { red "control: the approved sentences are not exempt from the never list ($n)"; return 1; }
  cp "$TMP/privacy-good.html" "$TMP/privacy-stray.html"
  printf '<p>%s</p>\n' 'A stray line about the derp path and 0x1f bytes.' >> "$TMP/privacy-stray.html"
  n=$(privacy_never_count "$(page_text "$TMP/privacy-stray.html")")
  test "$n" -ge 1 || { red "control: the never list did not see a stray paragraph outside the approved sentences ($n)"; return 1; }
  echo "    control ok (an approved sentence deleted reds: privacy sentence missing; the approved sentences are exempt; a stray paragraph outside them reds the never list; the record paragraph put back reds: withdrawn)"
  test -f "$P" || { red "no $P (P6-D-20; BETA_APP_PRIVACY_URL points here)"; return 1; }
  t=$(page_text "$P")
  s=$(strip_html "$P")
  for str in "${PRIVACY_SENTENCES[@]}"; do
    n=$(printf '%s\n' "$t" | command grep -cF "$str" || true)
    test "$n" -ge 1 || { red "privacy sentence missing: \"$str\""; rc=1; }
  done
  n=$(printf '%s\n' "$t" | command grep -cEi "$PRIVACY_WITHDRAWN_REGEX" || true)
  test "$n" -eq 0 || { red "$n line(s) on the privacy page describing the withdrawn record or 'Send a report' (expected 0 — the public app keeps no record, 2026-10-03)"; rc=1; }
  n=$(privacy_never_count "$t")
  test "$n" -eq 0 || { red "$n never-list hit(s) in the privacy page's visible text outside the approved sentences"; rc=1; }
  n=$(printf '%s\n' "$t" | command grep -cEi "$VOICE_REGEX" || true)
  test "$n" -eq 0 || { red "$n word(s) outside Ferry's voice on the privacy page (beta/build/version/install/download/app store/expire/testflight/private testing)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -c '<script' || true)
  test "$n" -eq 0 || { red "script blocks on the privacy page = $n (expected 0 — it loads and runs nothing)"; rc=1; }
  for pat in "${REQUEST_PATTERNS[@]}"; do
    n=$(printf '%s\n' "$s" | command grep -cF "$pat" || true)
    test "$n" -eq 0 || { red "$n '$pat' on the privacy page — it makes no request"; rc=1; }
  done
  n=$(command grep -c '<html lang="en">' "$P" || true)
  test "$n" -eq 1 || { red "privacy html lang=en = $n"; rc=1; }
  sed -n '/<style>/,/<\/style>/p' index.html > "$TMP/style-index.css"
  sed -n '/<style>/,/<\/style>/p' "$P" > "$TMP/style-privacy.css"
  test -s "$TMP/style-privacy.css" && cmp -s "$TMP/style-index.css" "$TMP/style-privacy.css" \
    || { red "privacy/index.html's <style> block differs from index.html's (one design — copy it)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -oE '#[0-9A-Fa-f]{3,8}\b' | command grep -c . || true)
  test "$n" -eq 14 || { red "privacy hex colour literals = $n (expected exactly 14: the 12 variable values and the 2 theme-colors; the privacy page has no tile)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF '<a href="/">' || true)
  test "$n" -eq 1 || { red "privacy <a href=\"/\"> = $n (expected exactly 1 — the way back)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF '<meta name="referrer" content="no-referrer">' || true)
  test "$n" -eq 1 || { red "privacy referrer no-referrer meta = $n (expected 1)"; rc=1; }
  n=$(strip_html index.html | command grep -cF '<a href="/privacy">Privacy</a>' || true)
  test "$n" -eq 1 || { red "index.html footer link <a href=\"/privacy\">Privacy</a> = $n (expected exactly 1 — P6-D-20: linked from the footer)"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-10 GREEN (privacy/index.html: the ${#PRIVACY_SENTENCES[@]} approved sentences, the withdrawn record paragraph 0, never list 0 outside them, voice list 0, no script, no request, index.html's style block, 14 hex literals, the way back; the footer links /privacy)"
}

# ---------------------------------------------------------------------------
# S-14 — the fallback and the link STAY gone (D-17, 2026-09-15; widened the
# same day by ruling 38, after three measured defeaters). cdn-gates.sh owns
# S-11..S-13, so the next free number here is 14.
#
# S-2, S-4 and S-5 each assert an absence inside the gate that owns that part of
# the page, in the shapes those parts have today. S-14 says it plainly and
# without shape, over the RAW bytes, and it now answers the three questions the
# first version could not:
#
#   (a) WHICH FILES. The set is DISCOVERED, never enumerated: the HTML files git
#       tracks must equal S14_FILES exactly, and a page that is served without
#       being in this list reds and names itself. Measured 2026-09-15: a new page
#       carrying the withdrawn link left all eleven gates green, because every
#       gate named its own files. `git ls-files` is the honest source HERE
#       because GitHub Pages serves the pushed git tree — a tracked file is
#       served, an untracked working-tree file is not, which is exactly what
#       ls-files says and exactly what a find over the working tree would get
#       wrong. Both agreed when this was written; they part company the moment
#       someone leaves an uncommitted page lying about. If this site ever grows a
#       build step, or the CDN is fed from somewhere other than this tree, this
#       clause must follow the publish root and say so.
#   (b) WHICH STRINGS. The five exact byte-strings, and the TestFlight HOST
#       matched CASE-INSENSITIVELY. Measured 2026-09-15: a mixed-case host under
#       an id other than the old one, and Apple's other public-invite URL form,
#       each served a working public link past every clause. D-17 means "no join
#       link is served", not "these byte-strings are absent".
#   (c) WHETHER THE PAGE STILL HAS ITS STORE BUTTONS. An absence clause that can
#       be satisfied by deleting the page is not a gate. The three store links
#       (App Store, Google Play, Microsoft Store) point at hosts different from
#       the forbidden one and no substring of it, so every served copy must still
#       carry each host exactly once. (Until the stores' own links replaced it,
#       this clause held the one TestFlight button's host, apps.apple.com.)
#
# ⚠ SELF-MATCH HAZARD (D-17). This script carries every forbidden string itself.
# S-14 reads HTML only — the discovery pattern is '*.html' and this file is .sh —
# never a tree-wide glob, never itself. A gate that reds on its own source gets
# weakened rather than fixed, which is how an absence gate dies.
S14_FILES=(404.html i/index.html index.html o/index.html privacy/index.html support/index.html terms/index.html)   # sorted
S14_SERVED=(index.html 404.html i/index.html o/index.html)                     # the four copies
S14_STRINGS=('location.hash' 'ferry://' 'testflight.apple.com/join' 'id="get-ferry"' 'id="open-ferry"')
S14_HOST='testflight.apple.com'          # matched -iF: the host, whatever the path or the case
S14_STORE_HOSTS=(apps.apple.com play.google.com apps.microsoft.com)   # the three store buttons' hosts, which must STAY
S14_STORE_IDS=(store-apple store-google store-microsoft)             # their anchors, in the same order
# s14_discover — the HTML files that will be served, sorted. Tracked, because
# what is pushed is what Pages serves.
s14_discover() { git ls-files '*.html' | sort; }
# s14_check FILE — one problem line per forbidden string present in FILE's raw
# bytes, plus one for the host in any case; no RED prefix, so the controls run
# the very code the verdict runs.
s14_check() {
  local f=$1 str n
  for str in "${S14_STRINGS[@]}"; do
    n=$(command grep -cF "$str" "$f" || true)
    test "$n" -eq 0 || echo "$f: $n line(s) carrying '$str' (expected 0 — D-14/D-15: the fragment fallback and the public join link are off the served bytes until WIRE ships)"
  done
  n=$(command grep -icF "$S14_HOST" "$f" || true)
  test "$n" -eq 0 || echo "$f: $n line(s) carrying the host '$S14_HOST' case-insensitively (expected 0 — D-17 as widened by ruling 38: no join link is served, in any spelling, on any path, under any id; the store buttons' hosts are different ones and do not match this)"
  return 0
}
s14() {
  local rc=0 f str out line n want got extra missing a b host
  # Control 1: each forbidden string, planted ALONE into a $TMP copy and inside
  # an HTML comment, must print its own problem line — five plants, five reds.
  for str in "${S14_STRINGS[@]}"; do
    printf '%s\n' '<main>ok</main>' "  <!-- planted: $str -->" > "$TMP/s14-plant.html"
    out=$(s14_check "$TMP/s14-plant.html")
    n=$(printf '%s\n' "$out" | command grep -cF "$str" || true)
    test "$n" -ge 1 || { red "control: the planted string '$str' was not seen on a \$TMP copy (got: '$(echo $out)')"; return 1; }
  done
  # Control 2: the host in a case NO exact string in the list would match, and
  # on a path that is not the old one, must still print — twice over, since both
  # defeaters were real.
  printf '%s\n' '<main>ok</main>' '  <a id="join-ferry" href="https://TestFlight.Apple.com/JOIN/x">Get Ferry</a>' > "$TMP/s14-case.html"
  out=$(s14_check "$TMP/s14-case.html")
  printf '%s\n' "$out" | command grep -qF "case-insensitively" \
    || { red "control: a mixed-case host was not seen on a \$TMP copy (got: '$(echo $out)')"; return 1; }
  printf '%s\n' '<main>ok</main>' '  <a id="join-ferry" href="https://testflight.apple.com/v1/invite/abc?ct=x">Get Ferry</a>' > "$TMP/s14-otherform.html"
  out=$(s14_check "$TMP/s14-otherform.html")
  printf '%s\n' "$out" | command grep -qF "case-insensitively" \
    || { red "control: the other public-invite URL form was not seen on a \$TMP copy (got: '$(echo $out)')"; return 1; }
  # Control 3: a SYNTHETIC page in the fifth file's shape (no button, no script,
  # the privacy page's) is silent, and a join link planted into it inside an HTML
  # comment prints. The real privacy/index.html is the VERDICT's subject and
  # never a control's baseline: a control that reds because its subject is dirty
  # reports a broken harness when the harness is fine. What guarantees the fifth
  # file is actually covered is clause (a) — drop it from S14_FILES and the
  # discovered set no longer matches, naming it.
  printf '%s\n' '<!doctype html><html lang="en"><body><main>' \
    '<h1>Privacy</h1>' \
    '<p>Ferry has no account and no server of its own.</p>' \
    '</main></body></html>' > "$TMP/s14-privacy-shape.html"
  out=$(s14_check "$TMP/s14-privacy-shape.html")
  [ -z "$out" ] || { red "control: a synthetic page in the privacy page's shape printed a problem: $(echo $out)"; return 1; }
  printf '%s\n' "  <!-- <a id=\"get-ferry\" href=\"https://testflight.apple.com/join/x\">Get Ferry</a> -->" >> "$TMP/s14-privacy-shape.html"
  out=$(s14_check "$TMP/s14-privacy-shape.html")
  printf '%s\n' "$out" | command grep -qF 'get-ferry' \
    || { red "control: a join link planted into the privacy-shaped page was not seen (got: '$(echo $out)')"; return 1; }
  # Control 4: a copy carrying none of them prints nothing.
  printf '%s\n' '<main>ok</main>' > "$TMP/s14-clean.html"
  out=$(s14_check "$TMP/s14-clean.html")
  [ -z "$out" ] || { red "control: a clean \$TMP copy printed a problem: $(echo $out)"; return 1; }
  # Control 5: the set comparison notices an extra page and a missing one.
  a=$(printf '%s\n' 404.html index.html | sort)
  b=$(printf '%s\n' 404.html index.html join/index.html | sort)
  out=$(comm -13 <(printf '%s\n' "$a") <(printf '%s\n' "$b"))
  test "$out" = "join/index.html" || { red "control: the set comparison did not name an extra page (got: '$(echo $out)')"; return 1; }
  out=$(comm -23 <(printf '%s\n' "$b") <(printf '%s\n' "$a"))
  test "$out" = "join/index.html" || { red "control: the set comparison did not name a missing page (got: '$(echo $out)')"; return 1; }
  # Control 6: each store clause can red — a synthetic page with the three anchors counts 1 for
  # each host, and deleting an anchor by its own id takes that host (and only that host) to 0.
  printf '%s\n' '<main>' \
    '  <a id="store-apple" class="button prominent" href="https://apps.apple.com/app/id1234567890">Ferry for iPhone, iPad and Mac</a>' \
    '  <a id="store-google" class="button prominent" href="https://play.google.com/store/apps/details?id=com.indiagram.ferry">Ferry for Android on Google Play</a>' \
    '  <a id="store-microsoft" class="button prominent" href="https://apps.microsoft.com/detail/ABCDEFGHIJKL">Ferry for Windows on Microsoft Store</a>' \
    '</main>' > "$TMP/s14-stores.html"
  for a in 0 1 2; do
    n=$(command grep -cF "${S14_STORE_HOSTS[$a]}" "$TMP/s14-stores.html" || true)
    test "$n" -eq 1 || { red "control: the synthetic page counts $n of '${S14_STORE_HOSTS[$a]}' (expected 1)"; return 1; }
    command grep -vF "id=\"${S14_STORE_IDS[$a]}\"" "$TMP/s14-stores.html" > "$TMP/s14-nostore.html"
    n=$(command grep -cF "${S14_STORE_HOSTS[$a]}" "$TMP/s14-nostore.html" || true)
    test "$n" -eq 0 || { red "control: deleting ${S14_STORE_IDS[$a]} left its host '${S14_STORE_HOSTS[$a]}' findable ($n) — that store clause could not red"; return 1; }
    for b in 0 1 2; do
      test "$a" -ne "$b" || continue
      n=$(command grep -cF "${S14_STORE_HOSTS[$b]}" "$TMP/s14-nostore.html" || true)
      test "$n" -eq 1 || { red "control: deleting ${S14_STORE_IDS[$a]} changed the count of '${S14_STORE_HOSTS[$b]}' to $n (expected 1 — each clause stands alone)"; return 1; }
    done
  done
  echo "    control ok (each of the five strings planted alone reds; a mixed-case host and the other invite form both red; a privacy-shaped page is silent and a plant into it reds; the set comparison names an extra and a missing page; deleting any one store anchor takes its own host to 0 and leaves the other two at 1)"
  # (a) the served set is DISCOVERED and must equal the list.
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || { red "the served set cannot be discovered here: $(pwd) is not a git checkout, and GitHub Pages serves the pushed tree — a gate that cannot discover its subject has measured nothing and must never read as a pass"; return 1; }
  want=$(printf '%s\n' "${S14_FILES[@]}" | sort)
  got=$(s14_discover)
  if [ "$want" != "$got" ]; then
    extra=$(comm -13 <(printf '%s\n' "$want") <(printf '%s\n' "$got"))
    missing=$(comm -23 <(printf '%s\n' "$want") <(printf '%s\n' "$got"))
    if [ -n "$extra" ]; then
      while IFS= read -r line; do red "the served set has a page S-14 does not cover: $line — it will be served and no clause reads it; add it to S14_FILES (ruling 38: the set is discovered, not enumerated)"; done <<< "$extra"
    fi
    if [ -n "$missing" ]; then
      while IFS= read -r line; do red "S14_FILES names $line, which git does not track — the list and the served set must be the same set"; done <<< "$missing"
    fi
    rc=1
  fi
  # (b) the strings and the host, per file.
  for f in "${S14_FILES[@]}"; do
    test -f "$f" || { red "no $f — S-14 names its files, and a missing one is a red, never a skip"; rc=1; continue; }
    out=$(s14_check "$f")
    if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; rc=1; fi
  done
  # (c) the three store buttons are still there, so (b) cannot be satisfied by deleting them.
  for f in "${S14_SERVED[@]}"; do
    test -f "$f" || continue
    for host in "${S14_STORE_HOSTS[@]}"; do
      n=$(command grep -cF "$host" "$f" || true)
      test "$n" -eq 1 || { red "$f: the store button's host '$host' = $n (expected exactly 1) — the absence clauses above must not be satisfiable by deleting a store button as well as the link"; rc=1; }
    done
  done
  test "$rc" -eq 0 || return 1
  echo "S-14 GREEN (${#S14_FILES[@]} HTML files discovered by git ls-files and equal to the list: $(printf '%s ' "${S14_FILES[@]}")| ${#S14_STRINGS[@]} strings and the host case-insensitively = 0 in each; each of the ${#S14_STORE_HOSTS[@]} store hosts once in each of the ${#S14_SERVED[@]} served copies)"
}

# ---------------------------------------------------------------------------
# S-15 — the Digital Asset Links file (ferry-android A5.7.3, 2026-10-06). Android
# verifies a Ferry build's /i/ and /o/ links at install or update by reading
# /.well-known/assetlinks.json, and the build opens those links itself only when
# the file names its package and the certificate the installed APK was signed
# with. So the fingerprints are held BY VALUE, exactly these four and in this
# order: Play's app-signing key in use; the previous app-signing key's classical
# and quantum-ready certificates; and the upload key (ferry-android's
# tools/upload-cert.sha256). One digit changed reds, and so does one dropped or
# one added. Valid JSON, exactly one statement with only `relation` and `target`,
# the relation handle_all_urls, the target android_app com.indiagram.ferry.
# s15_check prints problem lines (no RED prefix), so the controls run the very
# code the verdict runs.
S15_FILE=.well-known/assetlinks.json
S15_FPS=(
  '78:17:84:49:9C:98:5B:CF:8D:97:6C:E4:7C:BC:AF:B8:6A:C6:54:73:A8:78:33:16:4F:9D:5A:44:CE:02:54:7B'
  '84:D3:63:11:F8:17:7C:48:93:A2:CC:0A:B9:F3:9B:A5:D1:AB:D9:9C:05:E6:10:C9:A1:DF:BF:E0:51:D0:CA:45'
  '59:4C:79:68:34:1A:25:57:0C:FE:45:F4:64:74:21:55:D4:2B:71:B6:56:FF:D6:04:CF:9D:D3:88:9B:B2:17:48'
  '96:34:C5:CF:C3:0D:78:94:E6:03:76:AE:27:A5:32:21:1C:FA:F5:C8:25:25:F9:BE:4E:E3:EA:DB:52:C0:3C:67'
)
S15_PY='
import json, sys
want = sys.argv[2:]
try:
    j = json.load(open(sys.argv[1]))
except ValueError:
    print("assetlinks.json is not valid JSON"); sys.exit(0)
if not isinstance(j, list) or len(j) != 1:
    print("assetlinks.json is not a list of exactly 1 statement"); sys.exit(0)
s = j[0]
if not isinstance(s, dict) or sorted(s) != ["relation", "target"]:
    print("the statement holds %r (expected exactly relation and target)" % (sorted(s) if isinstance(s, dict) else s)); sys.exit(0)
if s["relation"] != ["delegate_permission/common.handle_all_urls"]:
    print("relation is %r (expected exactly [%r])" % (s["relation"], "delegate_permission/common.handle_all_urls"))
t = s["target"]
if not isinstance(t, dict) or sorted(t) != ["namespace", "package_name", "sha256_cert_fingerprints"]:
    print("the target holds %r (expected exactly namespace, package_name and sha256_cert_fingerprints)" % (sorted(t) if isinstance(t, dict) else t)); sys.exit(0)
if t["namespace"] != "android_app":
    print("namespace is %r (expected %r)" % (t["namespace"], "android_app"))
if t["package_name"] != "com.indiagram.ferry":
    print("package_name is %r (expected %r)" % (t["package_name"], "com.indiagram.ferry"))
if t["sha256_cert_fingerprints"] != want:
    print("sha256_cert_fingerprints are %r (expected exactly %r, by value and in order)" % (t["sha256_cert_fingerprints"], want))
'
s15_check() { python3 -c "$S15_PY" "$1" "${S15_FPS[@]}"; }
# s15_json FP... — a statement in the served shape, holding the fingerprints given.
s15_json() {
  local fps
  fps=$(printf '"%s",' "$@")
  printf '[{"relation":["delegate_permission/common.handle_all_urls"],"target":{"namespace":"android_app","package_name":"com.indiagram.ferry","sha256_cert_fingerprints":[%s]}}]\n' "${fps%,}"
}
s15() {
  local out line digit
  # Controls on synthetic JSON: the good shape prints nothing; one digit changed
  # in the in-use key reds; the upload key dropped reds; a fifth fingerprint
  # reds; another package reds.
  s15_json "${S15_FPS[@]}" > "$TMP/al-good.json"
  digit="${S15_FPS[0]%B}C"
  s15_json "$digit" "${S15_FPS[@]:1}" > "$TMP/al-digit.json"
  s15_json "${S15_FPS[@]:0:3}" > "$TMP/al-three.json"
  s15_json "${S15_FPS[@]}" "${S15_FPS[3]}" > "$TMP/al-five.json"
  s15_json "${S15_FPS[@]}" | sed 's/com\.indiagram\.ferry/com.indiagram.ferrx/' > "$TMP/al-package.json"
  out=$(s15_check "$TMP/al-good.json"); [ -z "$out" ] || { red "control: the good assetlinks shape printed a problem: $out"; return 1; }
  out=$(s15_check "$TMP/al-digit.json"); printf '%s\n' "$out" | command grep -qF "54:7C'" || { red "control: one digit changed in the in-use key was not noticed (got: '$out')"; return 1; }
  out=$(s15_check "$TMP/al-three.json"); printf '%s\n' "$out" | command grep -qF 'sha256_cert_fingerprints are' || { red "control: the upload key dropped was not noticed (got: '$out')"; return 1; }
  out=$(s15_check "$TMP/al-five.json"); printf '%s\n' "$out" | command grep -qF 'sha256_cert_fingerprints are' || { red "control: a fifth fingerprint was not noticed (got: '$out')"; return 1; }
  out=$(s15_check "$TMP/al-package.json"); printf '%s\n' "$out" | command grep -qF "package_name is 'com.indiagram.ferrx'" || { red "control: another package was not noticed (got: '$out')"; return 1; }
  echo "    control ok (good shape silent; one digit changed, a key dropped, a fifth key and another package each red)"
  test -f "$S15_FILE" || { red "no $S15_FILE — Android verifies a build's /i/ and /o/ links against it at install or update, and without it every invite link opens this page"; return 1; }
  out=$(s15_check "$S15_FILE")
  if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; return 1; fi
  echo "S-15 GREEN ($S15_FILE: one statement, handle_all_urls, android_app com.indiagram.ferry, the ${#S15_FPS[@]} fingerprints by value and in order)"
}

# ---------------------------------------------------------------------------
# S-16 — the invite page serves Android (ferry-android A5.7.3, 2026-10-06; the
# copy approved by the developer). Under /i/ on Android the page shows the Android
# links paragraph, verbatim, with the Google Play button, and hides the other two
# stores' buttons and the re-tap line; everywhere else the paragraph stays out of
# the accessibility tree. The switch is the user agent, written exactly so, in the
# one inline script (S-5); the rules are written exactly so. The iPhone copy is
# held by S-6 (its sentences) and S-2 and S-14 (its button), which stays in the
# bytes and is only hidden on Android. Google Play is public (since 2026-11-16),
# so the page carries ONE Play link, the id=store-google anchor with the app's
# package in its href, and no other: play.google.com on exactly one RAW line,
# case-insensitively, and that line is the anchor; zero market:// in the raw bytes.
# (Until Android went public this gate held zero Play links: the sender added
# the tester, and there was nothing to download from here.)
S16_LINKS='<p id="android-links" class="android">Once Ferry is installed: open Ferry, tap Scan a code, and scan the code on the other device. Or turn on Ferry'"'"'s links: in Android'"'"'s Settings, open Apps, then Ferry, then Open by default (Set as default on Samsung), turn on Open supported links, and add this site'"'"'s links. Then go back to the message and tap the invite link again.</p>'
S16_NONE='^    \.android \{ display: none; \}$'
S16_SHOW='^    body\.is-invite\.is-android \.android \{ display: block; \}$'
S16_HIDE='^    body\.is-invite\.is-android #store-apple, body\.is-invite\.is-android #store-microsoft, body\.is-invite\.is-android #again \{ display: none; \}$'
S16_SWITCH="if (navigator.userAgent.indexOf('Android') !== -1) { document.body.classList.add('is-android'); }"
S16_PLAY='play\.google\.com'
S16_MARKET='market://'
S16_PLAY_ID='id="store-google"'
S16_PLAY_HREF='href="https://play.google.com/store/apps/details?id=com.indiagram.ferry"'   # the package S-15 pins
# s16_play_check FILE — problem lines (no RED prefix) for the Play link in FILE's raw bytes, so the
# controls run the very code the verdict runs: play.google.com on exactly one line, that line the
# id=store-google anchor with the package's href; market:// on none.
s16_play_check() {
  local f=$1 n line
  n=$(command grep -ciE "$S16_PLAY" "$f" || true)
  test "$n" -eq 1 || echo "$f: $n line(s) carrying play.google.com in the raw bytes (expected exactly 1 — the one Google Play anchor, and no other, commented or not)"
  if [ "$n" -ge 1 ]; then
    line=$(command grep -iE "$S16_PLAY" "$f" | head -n 1 || true)
    printf '%s\n' "$line" | command grep -qF "$S16_PLAY_ID" || echo "$f: the play.google.com line is not the $S16_PLAY_ID anchor"
    printf '%s\n' "$line" | command grep -qF "$S16_PLAY_HREF" || echo "$f: the play.google.com line does not carry $S16_PLAY_HREF (the package S-15 pins)"
  fi
  n=$(command grep -ciF "$S16_MARKET" "$f" || true)
  test "$n" -eq 0 || echo "$f: $n line(s) carrying market:// in the raw bytes (expected 0 — the one Play link is the https URL)"
  return 0
}
s16() {
  local rc=0 s r n str pat out line
  # Controls on synthetic lines: each rule pattern matches its own line; a show
  # rule without body.is-invite counts 0 (the Android copy would leak off /i/);
  # a paragraph deleted counts 0; a Play link planted in a comment is seen.
  n=$(printf '%s\n' '    .android { display: none; }' | command grep -cE "$S16_NONE" || true)
  test "$n" -eq 1 || { red "control: the hide-by-default pattern did not match its own line ($n)"; return 1; }
  n=$(printf '%s\n' '    body.is-invite.is-android .android { display: block; }' | command grep -cE "$S16_SHOW" || true)
  test "$n" -eq 1 || { red "control: the show pattern did not match its own line ($n)"; return 1; }
  n=$(printf '%s\n' '    body.is-invite.is-android #store-apple, body.is-invite.is-android #store-microsoft, body.is-invite.is-android #again { display: none; }' | command grep -cE "$S16_HIDE" || true)
  test "$n" -eq 1 || { red "control: the other-stores-hiding pattern did not match its own line ($n)"; return 1; }
  n=$(printf '%s\n' '    body.is-invite.is-android #testing, body.is-invite.is-android #get-testflight, body.is-invite.is-android #again { display: none; }' | command grep -cE "$S16_HIDE" || true)
  test "$n" -eq 0 || { red "control: the old TestFlight-hiding rule was counted ($n)"; return 1; }
  n=$(printf '%s\n' '    body.is-invite.is-android #store-apple, body.is-invite.is-android #again { display: none; }' | command grep -cE "$S16_HIDE" || true)
  test "$n" -eq 0 || { red "control: a hide rule that leaves the Microsoft button showing on Android was counted ($n)"; return 1; }
  n=$(printf '%s\n' '    body.is-android .android { display: block; }' | command grep -cE "$S16_SHOW" || true)
  test "$n" -eq 0 || { red "control: a show rule without body.is-invite was counted ($n)"; return 1; }
  printf '%s\n' '<main>' "    $S16_LINKS" '</main>' > "$TMP/s16-both.html"
  command grep -vF 'id="android-links"' "$TMP/s16-both.html" > "$TMP/s16-one.html"
  n=$(command grep -cF "$S16_LINKS" "$TMP/s16-both.html" || true)
  test "$n" -eq 1 || { red "control: the links paragraph was not counted on a \$TMP copy ($n)"; return 1; }
  n=$(command grep -cF "$S16_LINKS" "$TMP/s16-one.html" || true)
  test "$n" -eq 0 || { red "control: deleting the links paragraph left it findable ($n)"; return 1; }
  # The Play link: the one anchor is silent; a second, commented, mixed-case Play link reds (2);
  # no Play link reds (0); a Play link under another id or to another package reds; market:// reds.
  printf '%s\n' '<main>' '  <a id="store-google" class="button prominent" href="https://play.google.com/store/apps/details?id=com.indiagram.ferry">Ferry for Android on Google Play</a>' '</main>' > "$TMP/s16-store.html"
  out=$(s16_play_check "$TMP/s16-store.html")
  [ -z "$out" ] || { red "control: the one Play anchor printed a problem: $(echo $out)"; return 1; }
  cp "$TMP/s16-store.html" "$TMP/s16-store-twice.html"
  printf '%s\n' '  <!-- <a href="https://Play.Google.com/store/apps/details?id=com.indiagram.ferry">Get Ferry</a> -->' >> "$TMP/s16-store-twice.html"
  out=$(s16_play_check "$TMP/s16-store-twice.html")
  printf '%s\n' "$out" | command grep -qF '2 line(s) carrying play.google.com' \
    || { red "control: a commented, mixed-case second Play link was not seen on a \$TMP copy (got: '$(echo $out)')"; return 1; }
  command grep -vF 'id="store-google"' "$TMP/s16-store.html" > "$TMP/s16-store-none.html"
  out=$(s16_play_check "$TMP/s16-store-none.html")
  printf '%s\n' "$out" | command grep -qF '0 line(s) carrying play.google.com' \
    || { red "control: a page with no Play link was not seen (got: '$(echo $out)')"; return 1; }
  sed 's/id="store-google"/id="get-ferry-android"/' "$TMP/s16-store.html" > "$TMP/s16-store-id.html"
  out=$(s16_play_check "$TMP/s16-store-id.html")
  printf '%s\n' "$out" | command grep -qF 'is not the id="store-google" anchor' \
    || { red "control: a Play link under another id was not seen (got: '$(echo $out)')"; return 1; }
  sed 's/id=com.indiagram.ferry/id=com.indiagram.other/' "$TMP/s16-store.html" > "$TMP/s16-store-pkg.html"
  out=$(s16_play_check "$TMP/s16-store-pkg.html")
  printf '%s\n' "$out" | command grep -qF 'the package S-15 pins' \
    || { red "control: a Play link to another package was not seen (got: '$(echo $out)')"; return 1; }
  cp "$TMP/s16-store.html" "$TMP/s16-market.html"
  printf '%s\n' '  <a href="market://details?id=com.indiagram.ferry">Open Play</a>' >> "$TMP/s16-market.html"
  out=$(s16_play_check "$TMP/s16-market.html")
  printf '%s\n' "$out" | command grep -qF 'market://' \
    || { red "control: a market:// link was not seen (got: '$(echo $out)')"; return 1; }
  echo "    control ok (the three rule patterns match their lines, and the old TestFlight-hiding rule and a rule that leaves Microsoft showing count 0; a show rule without body.is-invite counts 0; a deleted paragraph counts 0; the one Play anchor is silent; a second commented mixed-case Play link, no Play link, a Play link under another id or package, and a market:// link each print)"
  s=$(strip_html index.html)
  r=$(raw index.html)
  for str in "$S16_LINKS" "$S16_SWITCH"; do
    n=$(printf '%s\n' "$s" | command grep -cF "$str" || true)
    test "$n" -eq 1 || { red "not exactly once ($n): $str"; rc=1; }
  done
  for pat in "$S16_NONE" "$S16_SHOW" "$S16_HIDE"; do
    n=$(printf '%s\n' "$s" | command grep -cE "$pat" || true)
    test "$n" -eq 1 || { red "rule not exactly once ($n): $pat"; rc=1; }
  done
  n=$(printf '%s\n' "$s" | command grep -cF 'class="android"' || true)
  test "$n" -eq 1 || { red "class=\"android\" = $n (expected exactly 1, the Android links paragraph)"; rc=1; }
  out=$(s16_play_check index.html)
  if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; rc=1; fi
  test "$rc" -eq 0 || return 1
  echo "S-16 GREEN (the Android links paragraph verbatim, once; shown only under /i/ on Android, with the Google Play button shown and the other two stores' buttons and the re-tap line hidden; the user-agent switch once; one Play link in the raw bytes, the id=store-google anchor; no market://)"
}

# ---------------------------------------------------------------------------
# S-17 — support/index.html, the support page Ferry's App Store listing names as
# its support URL (Ferry Phase 10.2.10; ruled by ferry-operator, 2026-10-06, with
# the one address the developer chose). One sentence naming ONE email address,
# exactly once in the RAW bytes: as plain text, with no mailto (a mailto would be
# the address a second time), no form, no other contact, nothing embedded. No
# other email-shaped string anywhere in the raw bytes, a comment included. It loads
# nothing, as the privacy page loads nothing (S-10's checks), and it wears
# index.html's own <style> block. s17_check prints problem lines for a file (no RED
# prefix), so the controls run the very code the verdict runs.
SUPPORT_ADDR='contact@indiagram.com'
SUPPORT_1="Questions, problems or feedback about Ferry? Email $SUPPORT_ADDR."
EMAIL_ERE='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
s17_check() {
  local f=$1 r t n pat
  r=$(raw "$f")
  t=$(page_text "$f")
  n=$(printf '%s\n' "$t" | command grep -cF "$SUPPORT_1" || true)
  test "$n" -eq 1 || echo "$f: the support sentence = $n (expected exactly 1, verbatim: \"$SUPPORT_1\")"
  n=$(printf '%s\n' "$r" | command grep -oF "$SUPPORT_ADDR" | command grep -c . || true)
  test "$n" -eq 1 || echo "$f: the address $SUPPORT_ADDR = $n in the raw bytes (expected exactly 1: one address, once, as plain text)"
  n=$(printf '%s\n' "$r" | command grep -oE "$EMAIL_ERE" | command grep -cvxF "$SUPPORT_ADDR" || true)
  test "$n" -eq 0 || echo "$f: $n other email-shaped string(s) in the raw bytes (expected 0: the page names one address)"
  for pat in 'mailto:' 'tel:' '<form' '<input' '<iframe' '<img' '<object' '<embed'; do
    n=$(printf '%s\n' "$r" | command grep -ciF "$pat" || true)
    test "$n" -eq 0 || echo "$f: $n line(s) carrying '$pat' in the raw bytes (expected 0: no other contact, no form, nothing embedded)"
  done
  n=$(printf '%s\n' "$r" | command grep -c '<script' || true)
  test "$n" -eq 0 || echo "$f: script blocks = $n in the raw bytes (expected 0: it loads and runs nothing)"
  for pat in "${REQUEST_PATTERNS[@]}"; do
    n=$(printf '%s\n' "$r" | command grep -cF "$pat" || true)
    test "$n" -eq 0 || echo "$f: $n '$pat' in the raw bytes (expected 0: it makes no request)"
  done
  n=$(printf '%s\n' "$t" | command grep -cEi "$NEVER_REGEX" || true)
  test "$n" -eq 0 || echo "$f: $n never-list hit(s) in the visible text / content= values"
  n=$(printf '%s\n' "$t" | command grep -cEi "$VOICE_REGEX" || true)
  test "$n" -eq 0 || echo "$f: $n word(s) outside Ferry's voice (beta/build/version/install/download/app store/expire/testflight/private testing)"
  return 0
}
s17() {
  local rc=0 s n out line P=support/index.html
  # Controls on synthetic pages: the one sentence alone is silent; a mailto beside
  # it reds twice (the address counted 2, and the mailto); another address planted
  # INSIDE AN HTML COMMENT reds (a comment is served); a script src reds; the
  # sentence deleted reds.
  printf '%s\n' '<main>' "<p>$SUPPORT_1</p>" '</main>' > "$TMP/s17-good.html"
  out=$(s17_check "$TMP/s17-good.html")
  [ -z "$out" ] || { red "control: the synthetic support page printed a problem: $(echo $out)"; return 1; }
  printf '%s\n' '<main>' "<p>$SUPPORT_1 <a href=\"mailto:$SUPPORT_ADDR\">Write</a></p>" '</main>' > "$TMP/s17-mailto.html"
  out=$(s17_check "$TMP/s17-mailto.html")
  { printf '%s\n' "$out" | command grep -qF "= 2 in the raw bytes" && printf '%s\n' "$out" | command grep -qF "'mailto:'"; } \
    || { red "control: a mailto beside the sentence was not seen as the address twice and a mailto (got: '$(echo $out)')"; return 1; }
  printf '%s\n' '<main>' "<p>$SUPPORT_1</p>" '<!-- old: someone.else@example.org -->' '</main>' > "$TMP/s17-other.html"
  out=$(s17_check "$TMP/s17-other.html")
  printf '%s\n' "$out" | command grep -qF "1 other email-shaped string(s)" \
    || { red "control: another address planted inside an HTML comment was not seen (got: '$(echo $out)')"; return 1; }
  printf '%s\n' '<main>' "<p>$SUPPORT_1</p>" '</main>' '<script src="https://example.org/x.js"></script>' > "$TMP/s17-script.html"
  out=$(s17_check "$TMP/s17-script.html")
  { printf '%s\n' "$out" | command grep -qF "script blocks = 1" && printf '%s\n' "$out" | command grep -qF "'<script src'"; } \
    || { red "control: a planted script src was not seen as a script and a request (got: '$(echo $out)')"; return 1; }
  printf '%s\n' '<main>' '<p>Questions? Write to us.</p>' '</main>' > "$TMP/s17-nosentence.html"
  out=$(s17_check "$TMP/s17-nosentence.html")
  { printf '%s\n' "$out" | command grep -qF "the support sentence = 0" && printf '%s\n' "$out" | command grep -qF "= 0 in the raw bytes"; } \
    || { red "control: the sentence deleted was not seen (got: '$(echo $out)')"; return 1; }
  echo "    control ok (the sentence alone is silent; a mailto beside it reds twice; another address inside a comment reds; a script src reds twice; the sentence deleted reds)"
  test -f "$P" || { red "no $P (Ferry 10.2.10: the App Store listing's support URL is https://ferry.indiagram.com/support/)"; return 1; }
  out=$(s17_check "$P")
  if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; rc=1; fi
  s=$(strip_html "$P")
  n=$(command grep -c '<html lang="en">' "$P" || true)
  test "$n" -eq 1 || { red "support html lang=en = $n"; rc=1; }
  sed -n '/<style>/,/<\/style>/p' index.html > "$TMP/s17-style-index.css"
  sed -n '/<style>/,/<\/style>/p' "$P" > "$TMP/s17-style-support.css"
  test -s "$TMP/s17-style-support.css" && cmp -s "$TMP/s17-style-index.css" "$TMP/s17-style-support.css" \
    || { red "support/index.html's <style> block differs from index.html's (one design — copy it)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -oE '#[0-9A-Fa-f]{3,8}\b' | command grep -c . || true)
  test "$n" -eq 14 || { red "support hex colour literals = $n (expected exactly 14: the 12 variable values and the 2 theme-colors; the support page has no tile)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF '<a href="/">' || true)
  test "$n" -eq 1 || { red "support <a href=\"/\"> = $n (expected exactly 1 — the way back)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF '<meta name="referrer" content="no-referrer">' || true)
  test "$n" -eq 1 || { red "support referrer no-referrer meta = $n (expected 1)"; rc=1; }
  # The landing page must link here. Added 2026-12-06: the developer found that the
  # site linked /privacy from its footer and nothing linked /support, so the page the
  # App Store listing points at was reachable only by typing its URL. S-10 has asserted
  # the privacy link since P6-D-20 and no gate asserted this one -- the asymmetry was
  # checked IN, which is why it survived every green run. The slash matches the store's
  # own support URL, recorded in this gate's own missing-file red above.
  n=$(strip_html index.html | command grep -cF '<a href="/support/">Support</a>' || true)
  test "$n" -eq 1 || { red "index.html footer link <a href=\"/support/\">Support</a> = $n (expected exactly 1 — the store's support URL is this page, so a visitor who lands on the site must be able to reach it)"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-17 GREEN ($P: the one sentence; $SUPPORT_ADDR once in the raw bytes and no other email-shaped string; no mailto, form or embed; no script, no request; never/voice lists 0; lang=en; index.html's style block; 14 hex literals; the way back; no-referrer; the landing page's footer links /support/)"
}

# ---------------------------------------------------------------------------
# S-18 — terms/index.html, the page behind the app's line "The full terms are on
# Ferry's website." (Ferry Phase 13.2.1.3: Copy.swift's termsHeading, termsLegal,
# termsHarm and termsYours, approved by the developer on 2026-12-09 for Ferry
# 0.4.0, "terms as drawn"). The h1 and the three sentences, verbatim, each exactly
# once, and nothing else said: the page is those terms, and the app's own pointer
# line is not on it. It loads nothing, as the privacy and support pages load nothing
# (S-10, S-17), wears index.html's own <style> block, and the landing page's footer
# links it. s18_check prints problem lines for a file (no RED prefix), so the
# controls run the very code the verdict runs.
TERMS_H1='Ferry’s terms, in short'
TERMS_1='Use Ferry only for what’s legal where you are.'
TERMS_2='Don’t use Ferry to harass, threaten or harm anyone, or to share pictures of someone without their consent.'
TERMS_3='Ferry can’t see what you send, so what you send is yours to answer for. If someone sends you something harmful, use Report in their details.'
s18_check() {
  local f=$1 r t n pat str
  r=$(raw "$f")
  t=$(page_text "$f")
  for str in "$TERMS_1" "$TERMS_2" "$TERMS_3"; do
    n=$(printf '%s\n' "$t" | command grep -cF "$str" || true)
    test "$n" -eq 1 || echo "$f: the terms sentence = $n (expected exactly 1, verbatim: \"$str\")"
  done
  n=$(printf '%s\n' "$t" | command grep -cF "$TERMS_H1" || true)
  test "$n" -eq 1 || echo "$f: the terms heading = $n (expected exactly 1, verbatim: \"$TERMS_H1\")"
  n=$(printf '%s\n' "$r" | command grep -c '<script' || true)
  test "$n" -eq 0 || echo "$f: script blocks = $n in the raw bytes (expected 0: it loads and runs nothing)"
  for pat in "${REQUEST_PATTERNS[@]}"; do
    n=$(printf '%s\n' "$r" | command grep -cF "$pat" || true)
    test "$n" -eq 0 || echo "$f: $n '$pat' in the raw bytes (expected 0: it makes no request)"
  done
  n=$(printf '%s\n' "$t" | command grep -cEi "$NEVER_REGEX" || true)
  test "$n" -eq 0 || echo "$f: $n never-list hit(s) in the visible text / content= values"
  n=$(printf '%s\n' "$t" | command grep -cEi "$VOICE_REGEX" || true)
  test "$n" -eq 0 || echo "$f: $n word(s) outside Ferry's voice (beta/build/version/install/download/app store/expire/testflight/private testing)"
  return 0
}
s18() {
  local rc=0 s n out line i P=terms/index.html
  local -a sent=("$TERMS_1" "$TERMS_2" "$TERMS_3")
  # Controls on synthetic pages: the heading and the three sentences alone are
  # silent; each sentence deleted reds by its own line; a script src reds.
  printf '%s\n' '<main>' "<h1>$TERMS_H1</h1>" "<p>$TERMS_1</p>" "<p>$TERMS_2</p>" "<p>$TERMS_3</p>" '</main>' > "$TMP/s18-good.html"
  out=$(s18_check "$TMP/s18-good.html")
  [ -z "$out" ] || { red "control: the synthetic terms page printed a problem: $(echo $out)"; return 1; }
  for i in 0 1 2; do
    command grep -vF "${sent[$i]}" "$TMP/s18-good.html" > "$TMP/s18-minus-$i.html"
    out=$(s18_check "$TMP/s18-minus-$i.html")
    printf '%s\n' "$out" | command grep -qF "the terms sentence = 0" \
      || { red "control: terms sentence $((i + 1)) deleted was not seen (got: '$(echo $out)')"; return 1; }
  done
  command grep -vF "$TERMS_H1" "$TMP/s18-good.html" > "$TMP/s18-noh1.html"
  out=$(s18_check "$TMP/s18-noh1.html")
  printf '%s\n' "$out" | command grep -qF "the terms heading = 0" \
    || { red "control: the heading deleted was not seen (got: '$(echo $out)')"; return 1; }
  cp "$TMP/s18-good.html" "$TMP/s18-script.html"
  printf '%s\n' '<script src="https://example.org/x.js"></script>' >> "$TMP/s18-script.html"
  out=$(s18_check "$TMP/s18-script.html")
  { printf '%s\n' "$out" | command grep -qF "script blocks = 1" && printf '%s\n' "$out" | command grep -qF "'<script src'"; } \
    || { red "control: a planted script src was not seen as a script and a request (got: '$(echo $out)')"; return 1; }
  echo "    control ok (the heading and three sentences alone are silent; each sentence deleted reds; the heading deleted reds; a script src reds twice)"
  test -f "$P" || { red "no $P (Ferry 13.2.1.3: the app's line \"The full terms are on Ferry's website.\" points at this page)"; return 1; }
  out=$(s18_check "$P")
  if [ -n "$out" ]; then while IFS= read -r line; do red "$line"; done <<< "$out"; rc=1; fi
  s=$(strip_html "$P")
  n=$(command grep -c '<html lang="en">' "$P" || true)
  test "$n" -eq 1 || { red "terms html lang=en = $n"; rc=1; }
  sed -n '/<style>/,/<\/style>/p' index.html > "$TMP/s18-style-index.css"
  sed -n '/<style>/,/<\/style>/p' "$P" > "$TMP/s18-style-terms.css"
  test -s "$TMP/s18-style-terms.css" && cmp -s "$TMP/s18-style-index.css" "$TMP/s18-style-terms.css" \
    || { red "terms/index.html's <style> block differs from index.html's (one design — copy it)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -oE '#[0-9A-Fa-f]{3,8}\b' | command grep -c . || true)
  test "$n" -eq 14 || { red "terms hex colour literals = $n (expected exactly 14: the 12 variable values and the 2 theme-colors; the terms page has no tile)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF '<a href="/">' || true)
  test "$n" -eq 1 || { red "terms <a href=\"/\"> = $n (expected exactly 1 — the way back)"; rc=1; }
  n=$(printf '%s\n' "$s" | command grep -cF '<meta name="referrer" content="no-referrer">' || true)
  test "$n" -eq 1 || { red "terms referrer no-referrer meta = $n (expected 1)"; rc=1; }
  # The landing page must link here: the app's line says the full terms are on the
  # website, so a visitor who lands on the site must be able to reach them.
  n=$(strip_html index.html | command grep -cF '<a href="/terms/">Terms</a>' || true)
  test "$n" -eq 1 || { red "index.html footer link <a href=\"/terms/\">Terms</a> = $n (expected exactly 1 — the app says the full terms are on this website, so the landing page must link them)"; rc=1; }
  test "$rc" -eq 0 || return 1
  echo "S-18 GREEN ($P: the heading and the ${#sent[@]} approved sentences, each once; no script, no request; never/voice lists 0; lang=en; index.html's style block; 14 hex literals; the way back; no-referrer; the landing page's footer links /terms/)"
}

# ---------------------------------------------------------------------------
# The runner (ui-gates.sh's): FERRY_SITE_GATES selects by name; a name that is
# not a function is RED, not skipped — a typo must not print ok.
#
# A bare `|| true` on the dispatch line stood here until 2026-09-15 (ME-04,
# 08-PATTERNS.md § J5 — written out there, not here, because a gate that greps
# this script for the old shape must not find it in a comment about the fix): a
# gate that DIED before printing its red — a bad substitution, a missing file under
# set -e, a control that returned non-zero on its own — left FAILED at 0 and the
# run printed ok. Every red this script has ever printed came from red(); nothing
# read the status. ui-gates.sh fixed this shape; the site gates get it in the
# same commit as S-14, because a NEW absence gate is exactly the kind that can
# die early and would have been believed.
GATES="${FERRY_SITE_GATES:-s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 s14 s15 s16 s17 s18}"
for g in $GATES; do
  declare -F "$g" >/dev/null || { echo "RED: no gate named $g"; FAILED=1; continue; }
  "$g" || { FAILED=1; echo "RED: gate $g exited non-zero"; }
done
if [ "$FAILED" -ne 0 ]; then
  echo "==> site-gates: FAILED" >&2
  exit 1
fi
echo "==> site-gates: ok"
