#!/usr/bin/env bash
# engineering-baseline — Stage 1 automated scan.
# Usage: scan.sh [repo-dir]          (default: current directory)
# Read-only. Prints leads grouped by check ID; confirm each one by reading the code.
# Uses gitleaks / osv-scanner / pip-audit / pnpm / npm when installed, and plain git+grep otherwise.
set -uo pipefail

REPO="${1:-.}"
cd "$REPO" 2>/dev/null || { echo "Not a directory: $REPO" >&2; exit 2; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository: $REPO" >&2; exit 2; }

have() { command -v "$1" >/dev/null 2>&1; }
hdr()  { printf '\n## %s\n' "$1"; }
# Tracked source files, minus vendored, generated and binary paths.
FILES=$(git ls-files | grep -vE '(^|/)(node_modules|vendor|dist|build|out|\.next|coverage|__pycache__|\.venv|venv)/|\.(png|jpe?g|gif|webp|ico|svg|pdf|woff2?|ttf|otf|mp4|mp3|zip|gz|lock|min\.js)$|(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|poetry\.lock|uv\.lock)$')
search() { # search <regex> [file-filter-regex]
  local files; files=$(printf '%s\n' "$FILES" | grep -vE '\.(md|mdx|txt|rst)$')
  [ -n "${2:-}" ] && files=$(printf '%s\n' "$FILES" | grep -E "$2")
  [ -z "$files" ] && return 0
  printf '%s\n' "$files" | tr '\n' '\0' | xargs -0 grep -nIE "$1" 2>/dev/null | cut -c1-200 | head -40
}

echo "# engineering-baseline scan — $(basename "$(pwd)") — $(date -u +%Y-%m-%dT%H:%MZ)"
echo "commits: $(git rev-list --count HEAD 2>/dev/null || echo ?)  shallow: $(git rev-parse --is-shallow-repository)  files: $(printf '%s\n' "$FILES" | grep -c .)"

hdr "Stack (Stage 0)"
for f in package.json pnpm-lock.yaml package-lock.json yarn.lock requirements.txt pyproject.toml poetry.lock uv.lock pubspec.yaml build.gradle build.gradle.kts app/build.gradle.kts go.mod Cargo.toml composer.json Gemfile next.config.js next.config.mjs next.config.ts firebase.json firestore.rules storage.rules vercel.json render.yaml Dockerfile docker-compose.yml cloudbuild.yaml Procfile .htaccess; do
  [ -e "$f" ] && printf '  found %s\n' "$f"
done

hdr "S24/S2 — secrets in files and full git history"
if have gitleaks; then
  gitleaks git . --redact --no-banner -f json -r /tmp/eb-gitleaks-$$.json >/dev/null 2>&1
  if have jq && [ -s /tmp/eb-gitleaks-$$.json ]; then
    echo "  gitleaks history findings: $(jq length /tmp/eb-gitleaks-$$.json)"
    jq -r '.[] | "  \(.RuleID)\t\(.File):\(.StartLine)\tcommit \(.Commit[0:8])"' /tmp/eb-gitleaks-$$.json | sort -u | head -40
  else
    echo "  gitleaks: no findings in history"
  fi
  rm -f /tmp/eb-gitleaks-$$.json
  gitleaks dir . --redact --no-banner >/dev/null 2>&1 && echo "  gitleaks working tree: clean" || echo "  gitleaks working tree: FINDINGS — run: gitleaks dir . --redact -v"
else
  echo "  (gitleaks not installed — falling back to regex; install: https://github.com/gitleaks/gitleaks)"
  search '(sk_live_|sk_test_|rk_live_|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|ghp_[0-9A-Za-z]{36}|github_pat_|xox[baprs]-|-----BEGIN [A-Z ]*PRIVATE KEY|service_role|eyJhbGciOi[A-Za-z0-9_-]{20,})'
  echo "  history (added lines only):"
  git log -p --all --no-color 2>/dev/null | grep -nE '^\+.*(sk_live_|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY|service_role|ghp_[0-9A-Za-z]{36})' | cut -c1-120 | head -20
fi

hdr "S23 — sensitive or business files tracked in git"
git ls-files | grep -iE '(^|/)\.env($|\.)|\.pem$|\.key$|\.p12$|\.pfx$|\.keystore$|\.jks$|id_rsa|service-?account.*\.json|credentials.*\.json|\.sqlite3?$|\.db$|\.sql$|dump|backup|\.bak$' | grep -vE '\.env\.example$|\.env\.sample$|(^|/)(migrations?|migrate|schema|seeds?|supabase|drizzle|prisma|alembic)/' | sed 's/^/  /'
n=$(git ls-files | grep -ciE '\.(xlsx|xls|csv|pdf)$'); [ "$n" -gt 0 ] && echo "  $n spreadsheet/CSV/PDF files tracked (business data in git?)"
echo "  ever committed then deleted .env files:"; git log --all --diff-filter=D --name-only --format= 2>/dev/null | grep -iE '(^|/)\.env' | sort -u | sed 's/^/    /'

hdr "S11 — env handling"
[ -f .env.example ] || [ -f .env.sample ] && echo "  .env.example present" || echo "  no .env.example"
git check-ignore -q .env 2>/dev/null && echo "  .env is git-ignored" || echo "  .env is NOT git-ignored (add .env* to .gitignore)"
search 'getenv\(["'"'"'][A-Z_]*(SECRET|KEY|TOKEN|PASSWORD|PASS|DATABASE_URL)[A-Z_]*["'"'"'],\s*["'"'"'][^"'"'"']+|process\.env\.[A-Z_]*(SECRET|KEY|TOKEN|PASSWORD|DATABASE_URL)[A-Z_]*\s*(\|\||\?\?)\s*["'"'"'`]' | sed 's/^/  secret with a fallback default (fail-open risk): /' | head -15

hdr "S21 — vulnerable dependencies"
if have osv-scanner; then osv-scanner -r . 2>/dev/null | tail -25
else
  [ -f pnpm-lock.yaml ] && have pnpm && { echo "  pnpm audit --prod:"; pnpm audit --prod 2>/dev/null | tail -4 | sed 's/^/    /'; }
  [ -f package-lock.json ] && have npm && { echo "  npm audit --omit=dev:"; npm audit --omit=dev 2>/dev/null | tail -3 | sed 's/^/    /'; }
  for r in $(git ls-files | grep -E '(^|/)requirements[^/]*\.txt$'); do
    if have pip-audit; then echo "  pip-audit -r $r:"; pip-audit -r "$r" --progress-spinner off 2>/dev/null | tail -12 | sed 's/^/    /'
    else echo "  $r found — install pip-audit (pip install pip-audit)"; fi
  done
  [ -f pubspec.lock ] && echo "  pubspec.lock found — install osv-scanner to audit Dart deps"
  ls gradle*.lockfile app/gradle.lockfile >/dev/null 2>&1 || { [ -f build.gradle.kts ] || [ -f build.gradle ]; } && echo "  Gradle project — enable Dependabot or use osv-scanner"
fi

hdr "S22/E1 — lockfiles"
locks=$(git ls-files | grep -E '(^|/)(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?)$' | xargs -r -n1 dirname | sort | uniq -c | awk '$1>1{print "  multiple JS lockfiles in "$2}'); [ -n "$locks" ] && echo "$locks" || echo "  ok"

hdr "S10 — raw SQL / string-built queries (verify each)"
search 'f"[^"]*\b(SELECT|INSERT|UPDATE|DELETE)\b[^"]*\{|`[^`]*\b(SELECT|INSERT|UPDATE|DELETE)\b[^`]*\$\{|sql\.raw\(|\$queryRawUnsafe|\$executeRawUnsafe|execute\(f"|text\(f"|cursor\.execute\([^,)]*%[^,)]*\)' '\.(py|ts|tsx|js|mjs|php|rb|go|kt|dart)$'

hdr "S7 — XSS sinks (trace each source)"
search 'innerHTML|outerHTML|insertAdjacentHTML|dangerouslySetInnerHTML|document\.write\(|v-html|\{@html|unsafe_allow_html\s*=\s*True|mark_safe\(|\|\s*safe\b' '\.(html|js|mjs|ts|tsx|jsx|vue|svelte|py|jinja2?|j2)$'

hdr "S20 — debug / docs / source maps in production"
search 'debug\s*=\s*True|DEBUG\s*=\s*True|reload\s*=\s*True|productionBrowserSourceMaps\s*:\s*true|debuggable\s+true|showErrorDetails\s*=\s*true'
search 'ignoreBuildErrors\s*:\s*true|ignoreDuringBuilds\s*:\s*true' | sed 's/^/  E4 /'

hdr "S9 — admin tokens in URLs"
search '(\?|&)(t|token|key|admin|secret|apikey|api_key)=' '\.(py|ts|tsx|js|mjs|html)$' | head -15

hdr "S13 — CORS"
search 'allow_origins\s*=\s*\[\s*"\*"|Access-Control-Allow-Origin["'"'"']?\s*[,:]\s*["'"'"']\*|origin\s*:\s*(true|["'"'"']\*)|cors\(\)'

hdr "S14/S4 — security headers configured in repo"
for h in Strict-Transport-Security Content-Security-Policy X-Content-Type-Options Referrer-Policy Permissions-Policy X-Frame-Options frame-ancestors; do
  c=$(printf '%s\n' "$FILES" | tr '\n' '\0' | xargs -0 grep -lsiI "$h" 2>/dev/null | wc -l)
  printf '  %-28s %s\n' "$h" "$([ "$c" -gt 0 ] && echo "found in $c file(s)" || echo MISSING)"
done

hdr "S12 — rate limiting present?"
c=$(printf '%s\n' "$FILES" | tr '\n' '\0' | xargs -0 grep -lsiIE 'ratelimit|rate_limit|rateLimit|slowapi|express-rate-limit|@upstash/ratelimit|throttle' 2>/dev/null | wc -l); echo "  files mentioning rate limiting: $c"

hdr "S3 — database rules"
for f in firestore.rules storage.rules database.rules.json; do [ -f "$f" ] && { echo "  $f:"; grep -nE 'if true|request\.time <|allow (read|write)[^;]*: if request\.auth != null;' "$f" | sed 's/^/    risky: /'; }; done
n=$(git ls-files | grep -E '\.sql$' | tr '\n' '\0' | xargs -0 grep -lsiE 'enable row level security' 2>/dev/null | wc -l); [ "$n" -gt 0 ] && echo "  SQL files enabling RLS: $n"
search 'using\s*\(\s*true\s*\)' '\.sql$' | sed 's/^/  policy using(true): /'

hdr "E6–E9 — repo hygiene"
for f in README.md CLAUDE.md AGENTS.md SECURITY.md .github/dependabot.yml renovate.json .pre-commit-config.yaml lefthook.yml .husky; do printf '  %-28s %s\n' "$f" "$([ -e "$f" ] && echo yes || echo no)"; done
echo "  CI workflows: $(git ls-files '.github/workflows/*' | wc -l)"
echo "  test files: $(git ls-files | grep -ciE '(^|/)(tests?|__tests__|spec)/|\.(test|spec)\.[jt]sx?$|(^|/)test_[^/]*\.py$|_test\.(py|go|dart)$')"
echo "  error tracking (sentry etc.): $(printf '%s\n' "$FILES" | tr '\n' '\0' | xargs -0 grep -lsiIE 'sentry|bugsnag|rollbar|honeybadger' 2>/dev/null | wc -l) file(s)"
echo "  last commit: $(git log -1 --format=%cs)"

echo; echo "# Done. Every line above is a lead — confirm by reading the code before marking FAIL."
