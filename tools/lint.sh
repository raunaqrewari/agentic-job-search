#!/usr/bin/env bash
# lint.sh — repo health checks for agentic-job-search.
# Runs in CI (and locally). Catches the classes of bug we've hit by hand:
# dangling command/module references, broken setup.sh template paths, bad
# frontmatter, invalid JSON, shell syntax errors, and PII leaks.
# Exit 0 = clean; exit 1 = one or more checks failed.

set -uo pipefail
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"   # repo root

fails=0
pass() { printf "  \033[32m✓\033[0m %s\n" "$1"; }
fail() { printf "  \033[31m✗\033[0m %s\n" "$1"; fails=$((fails+1)); }
sec()  { printf "\n\033[1m%s\033[0m\n" "$1"; }

# ── 1. Every command resolves to an existing skill-module ────────────────────
sec "1. command → skill-module resolution"
for c in .claude/commands/*.md; do
  m=$(grep -oE '\.claude/skill-modules/[a-z0-9-]+\.md' "$c" | head -1)
  [ -z "$m" ] && { fail "$(basename "$c"): no skill-module reference"; continue; }
  [ -f "$m" ] && pass "$(basename "$c") → $m" || fail "$(basename "$c") → MISSING $m"
done

# ── 2. No dangling / renamed / space-form command references ──────────────────
sec "2. no dangling command references"
for tok in "job-search-source" "job-search-inbound"; do
  if git grep -qn "$tok" -- . ':!tools/lint.sh' 2>/dev/null; then
    fail "found removed reference: $tok"; git grep -n "$tok" -- . ':!tools/lint.sh' | sed 's/^/      /'
  else pass "no '$tok' references"; fi
done
if git grep -qnE '/job-search [a-z]' -- . ':!tools/lint.sh' 2>/dev/null; then
  fail "space-form '/job-search <verb>' command (should be hyphenated)"
  git grep -nE '/job-search [a-z]' -- . ':!tools/lint.sh' | sed 's/^/      /'
else pass "no space-form '/job-search <verb>' references"; fi

# ── 3. Every setup.sh template source exists ─────────────────────────────────
sec "3. setup.sh template sources exist"
missing=0
while IFS= read -r src; do
  f="${src/\$REPO_DIR/.}"
  [ -f "$f" ] || { fail "setup.sh references missing template: $f"; missing=1; }
done < <(grep -oE '\$REPO_DIR/templates/[^"]+' setup.sh | sort -u)
[ "$missing" = 0 ] && pass "all copy_template sources present"

# ── 4. Shell scripts parse (bash -n) ─────────────────────────────────────────
sec "4. shell syntax (bash -n)"
while IFS= read -r sh; do
  bash -n "$sh" 2>/dev/null && pass "$sh" || fail "$sh has a syntax error"
done < <(find . -name '*.sh' -not -path './.git/*' | sort)

# ── 4b. Python files compile ─────────────────────────────────────────────────
sec "4b. python syntax (py_compile)"
found_py=0
while IFS= read -r py; do
  found_py=1
  python3 -m py_compile "$py" 2>/dev/null && pass "$py" || fail "$py has a syntax error"
done < <(find tools tests -name '*.py' 2>/dev/null | sort)
[ "$found_py" = 0 ] && pass "(no python files)"

# ── 5. JSON files parse ──────────────────────────────────────────────────────
sec "5. JSON validity"
for j in config.example.json; do
  python3 -c "import json,sys; json.load(open('$j'))" 2>/dev/null && pass "$j" || fail "$j is not valid JSON"
done

# ── 6. Frontmatter present on commands / skill-modules / agents ──────────────
sec "6. frontmatter present"
for f in .claude/commands/*.md .claude/skill-modules/*.md .claude/agents/*.md; do
  [ -f "$f" ] || continue
  head -1 "$f" | grep -q '^---$' && pass "$(echo "$f" | sed 's#.claude/##')" || fail "$f: missing YAML frontmatter"
done

# ── 7. Privacy auto-fail scan (nothing personal ships) ───────────────────────
sec "7. privacy auto-fail scan"
priv_ok=1
# NOTE: this script contains the very tokens it searches for, so it must be
# excluded from every scan — git grep only sees TRACKED files, so once committed
# the linter would self-match (this exact bug was caught by CI, not local runs).
X=(':!tools/lint.sh')
# home paths (the agents' scan-instruction text uses /Users/[a-z]+/, which does NOT match /Users/[a-z]<letter>)
git grep -qnE "/Users/[a-z]" -- . "${X[@]}" 2>/dev/null && { fail "absolute home path (/Users/...)"; priv_ok=0; git grep -nE "/Users/[a-z]" -- . "${X[@]}" | sed 's/^/      /'; }
# personal email (match any gmail / *.local, no hard-coded personal address in this file)
git grep -qniE "[a-z0-9._-]+@gmail\.com|[a-z0-9._-]+@[a-z0-9-]+\.local" -- . ':!LICENSE' "${X[@]}" 2>/dev/null && { fail "personal email in tree"; priv_ok=0; }
# author's private projects / employers as data
git grep -qniE "\bkindrd\b|menlo park" -- . "${X[@]}" 2>/dev/null && { fail "private project / employer token"; priv_ok=0; }
# secrets
git grep -qnE "sk-ant-|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20}|-----BEGIN [A-Z]+ PRIVATE KEY-----" -- . "${X[@]}" 2>/dev/null && { fail "possible secret/token"; priv_ok=0; }
[ "$priv_ok" = 1 ] && pass "no PII / secrets in tracked files"

# ── Result ───────────────────────────────────────────────────────────────────
echo
if [ "$fails" -eq 0 ]; then
  printf "\033[32mlint OK — all checks passed\033[0m\n"; exit 0
else
  printf "\033[31mlint FAILED — %d check(s) failed\033[0m\n" "$fails"; exit 1
fi
