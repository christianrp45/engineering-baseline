---
name: engineering-baseline
description: >-
  Step-by-step security and engineering baseline that takes any app, including
  vibe-coded or AI-generated ones, to startup-grade before launch. 14 stages, 27
  security checks aligned with OWASP Top 10:2025 and 24 engineering practices
  (repo, CI/CD, environments, tests, observability, backups, incident response,
  privacy, SLSA, DORA). Covers Next.js, Node/NestJS, Python (FastAPI, Django,
  Flask, Streamlit), Supabase, Firebase, Postgres, Flutter, Android and static
  sites. Use when the user asks to audit, harden, secure or professionalize an
  app; asks "is my app ready to launch", "security checklist", "pre-launch
  review", "production readiness", "deixar no padrão de startup", "checar
  segurança"; before any production deploy; when starting a new project; or
  monthly on live projects. Modes: audit (report only), fix (audit + apply
  fixes), new (scaffold a project the right way).
license: MIT
metadata:
  version: 1.0.0
  references: [OWASP Top 10:2025, OWASP ASVS, NIST SSDF, SLSA, OpenSSF Scorecard, DORA, 12-factor]
---

# Engineering Baseline

One skill, 14 stages, every app. It turns "it works on my machine" into "a startup would ship this".

Every check has an ID: **S1–S27** for security and **E1–E24** for engineering. Use the IDs in the report so results can be compared month to month.

## Pick the mode

| The user says | Mode | What you do |
|---|---|---|
| "audit", "check", "is it ready", "review" | **audit** | Run the stages and report. Change nothing. |
| "fix", "harden", "secure it", "apply" | **fix** | Audit first, show the report, then fix in priority order on a branch, with one commit per fix. |
| "new project", "start", "scaffold" | **new** | Apply stages 9–12 up front and build the security checks into the code from the first commit. |

If the mode is unclear, use **audit**. Never fix silently.

## Pick the level

Scale the work to the project. Ask only if you can't tell from the repo.

| Level | Project | Stages that apply |
|---|---|---|
| **L1** | Prototype, landing page, static site | 0, 1, 2, 6, 8, 9, 14 |
| **L2** | Deployed app, no outside users yet | all stages, but E-items only up to L2 |
| **L3** | Real users | all stages |
| **L4** | Money, health, biometrics, children, or other sensitive data | all stages, plus the L4 items marked ◆ |

## Rules for every stage

1. **Evidence or it didn't happen.** Every status gets proof: `file:line`, a command and its output, or a config value.
2. **Statuses:** `PASS`, `FAIL`, `N/A` (with the reason), and `CAN'T VERIFY` (it lives in a dashboard you can't reach, so tell the user exactly where to look).
3. **Severity for each FAIL:** `CRITICAL` (exploitable now, data or money at risk), `HIGH`, `MEDIUM` or `LOW`.
4. **Read the code, then try to break it.** A route that "looks protected" is only PASS after the stage 13 test.
5. **Smallest fix that fully works.** Prefer the platform's built-in feature over a new dependency.
6. **Never print secret values.** Redact them in all output, keeping the first 4 characters at most.
7. **Load only the reference file for the stage you're on.** That keeps the context small.

---

## The 14 stages

### Stage 0: Scope (always)
Detect the stack, hosting, database, auth provider, payment provider, and whether the repo is public. Classify the level (L1–L4) and the mode. List the entry points: pages, API routes, server actions, cron jobs, webhooks, admin pages, mobile app.
→ `references/00-scope.md`

### Stage 1: Automated scan (always)
Run `scripts/scan.sh <repo>`. It covers secrets in the files and in the full Git history, vulnerable dependencies for every lockfile, exposed files, debug flags, missing security headers, and raw SQL. Use the output as leads, not verdicts: confirm each hit by reading the code.
→ `scripts/scan.sh`

### Stage 2: Secrets (S2, S11, S23, S24, S25)
API keys only on the server; environment variables validated at boot; no sensitive files in the repo or on the site; Git history clean; leaked keys revoked and rotated.
→ `references/01-secrets.md`

### Stage 3: Access (S1, S5, S9, S15, S16)
Auth through a proven provider, authorization on **every** route (no IDOR), password hashing, admin locked on the server, secure cookies, CSRF.
→ `references/02-access.md`

### Stage 4: Data (S3, S10)
Row-level security or rules that deny by default, database closed to the internet, parameterized queries, backups, privacy.
→ `references/03-data.md`

### Stage 5: Input and output (S6, S7, S20)
Server-side validation, XSS protection, debug mode off, generic errors, fail closed.
→ `references/04-input-output.md`

### Stage 6: Transport and browser (S4, S12, S13, S14)
HTTPS plus HSTS, rate limits, strict CORS, security headers.
→ `references/05-transport.md`

### Stage 7: Sensitive flows (S17, S18, S19)
Password reset links that expire and work once, upload type and size limits, prices and payments checked on the server.
→ `references/06-sensitive-flows.md`

### Stage 8: Supply chain (S21, S22, E7)
Zero critical or high vulnerabilities, unused packages removed, Dependabot or Renovate on, one lockfile.
→ `references/07-supply-chain.md`

### Stage 9: Repository and code quality (E1–E6)
Predictable structure, README and agent instructions, lint and format, strict types (no `ignoreBuildErrors`), conventional commits, pre-commit secret scanning.
→ `references/08-repository.md`

### Stage 10: Delivery (E8–E12)
PR flow with a protected main branch, CI on every PR, separate dev/preview/prod with **separate databases**, versioned migrations, tested rollback.
→ `references/09-delivery.md`

### Stage 11: Tests (E13–E15)
A test pyramid sized to the risk, a regression test for every bug fix, and **access-control tests in CI**.
→ `references/10-testing.md`

### Stage 12: Operations (S8, E16–E24)
Error tracking, structured security logs and alerts, uptime monitoring, SLO, feature flags, tested backup restore, ADRs, privacy/LGPD/GDPR, ◆ threat model, ◆ SLSA build, ◆ Scorecard and SAST, ◆ incident plan, ◆ MFA everywhere.
→ `references/11-operations.md`

### Stage 13: Attack your own app (S26, S27)
Try to break it: requests without login, user A asking for user B's data, a regular user calling admin routes, XSS and SQLi payloads, a login flood, a fake upload, a tampered price. Turn the access tests into CI tests.
→ `references/12-verification.md`

### Stage 14: Report and plan (always)
Fill `templates/REPORT.md`: a scorecard of every ID, the FAILs by severity, what was fixed (with commits), what the user must do (dashboards, key rotation), and the next three actions.
→ `templates/REPORT.md`

---

## Priority order for fixes

1. Leaked secrets: revoke and rotate them **first**, before any code change.
2. Critical dependency vulnerabilities (RCE, auth bypass).
3. Broken access control (IDOR, open admin, open database rules).
4. Injection and XSS.
5. Payments and money.
6. Everything else HIGH, then MEDIUM. LOW goes on a backlog.

## Templates you can drop into the project

| File | What it is |
|---|---|
| `templates/ci.yml` | GitHub Actions CI: lint, types, tests, audit, secret scan, build |
| `templates/dependabot.yml` | Weekly grouped dependency updates |
| `templates/SECURITY.md` | Vulnerability disclosure policy |
| `templates/INCIDENT.md` | Incident runbook and blameless post-mortem |
| `templates/ADR.md` | Architecture decision record |
| `templates/security-headers.md` | Header snippets for Next.js, Vercel, Firebase, FastAPI, Express, Apache and Nginx |
| `templates/access-control.test.md` | Access-control test patterns (Playwright, pytest, Jest) |
| `templates/REPORT.md` | The audit report |

## Working with AI coding agents

- The agent works on a branch and opens a PR, never pushing straight to main on a live project.
- Each project has a `CLAUDE.md` or `AGENTS.md` with the stack, commands, environments and hard rules (for example, "never run migrations against production").
- A session that changes code ends with lint, types and tests green, and with this baseline re-checked on the items it touched.
- Track pending security work as issues in the repo, not only in the agent's memory.
