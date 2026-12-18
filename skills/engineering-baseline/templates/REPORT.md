# Engineering Baseline Report: <project>

```
Date: <YYYY-MM-DD>   Mode: audit|fix|new   Level: L1|L2|L3|L4   Repo: public|private
Stack: <frontend> / <backend> / <db> / <auth> / <payments> / <hosting>
Entry points: <n> API routes · <n> server actions · <n> admin pages · <n> webhooks · <n> crons
Scorecard: Security <passed>/<applicable>  ·  Engineering <passed>/<applicable>
```

## 1. Fix first

| # | ID | Severity | Finding | Evidence | Fix |
|---|---|---|---|---|---|
| 1 | S? | CRITICAL | <one sentence: what an attacker can do> | `file:line` / command output | <smallest fix> |

## 2. Security scorecard (S1–S27)

| ID | Check | Status | Evidence / note |
|---|---|---|---|
| S1 | Real authentication + authorization on every route | | |
| S2 | API keys hidden (server only, public keys restricted) | | |
| S3 | Database protected (RLS / rules / network / backups) | | |
| S4 | HTTPS enforced + HSTS | | |
| S5 | Passwords hashed (argon2id / bcrypt ≥12) | | |
| S6 | Input validated on the server | | |
| S7 | XSS protection | | |
| S8 | Suspicious activity monitored + alerts | | |
| S9 | Admin routes locked on the server | | |
| S10 | Parameterized queries | | |
| S11 | Env vars validated at boot, no fail-open | | |
| S12 | Rate limiting on expensive/auth endpoints | | |
| S13 | CORS restricted | | |
| S14 | Security headers | | |
| S15 | Session cookies HttpOnly/Secure/SameSite | | |
| S16 | CSRF protection | | |
| S17 | Password reset link expires, single use | | |
| S18 | Uploads limited by type (content) and size | | |
| S19 | Prices and payments verified on the server | | |
| S20 | Debug off in production, generic errors, fail closed | | |
| S21 | No critical/high vulnerable dependencies | | |
| S22 | Unused packages removed, single lockfile | | |
| S23 | No exposed files in repo or on the site | | |
| S24 | Git history scanned for secrets | | |
| S25 | Compromised keys revoked and rotated | | |
| S26 | Complete security review done | | |
| S27 | Protections tested (Stage 13 table) | | |

## 3. Engineering scorecard (E1–E24)

| ID | Practice | Status | Note |
|---|---|---|---|
| E1 | Predictable structure, no business data in git | | |
| E2 | README + CLAUDE.md/AGENTS.md | | |
| E3 | Lint + format | | |
| E4 | Strict types, no ignoreBuildErrors | | |
| E5 | Conventional commits | | |
| E6 | Pre-commit with secret scanning | | |
| E7 | Dependabot / Renovate | | |
| E8 | PR flow + protected main | | |
| E9 | CI on every PR | | |
| E10 | Separate dev/preview/prod with separate databases | | |
| E11 | Versioned migrations | | |
| E12 | Rollback tested | | |
| E13 | Test pyramid sized to risk | | |
| E14 | Regression test per bug fix | | |
| E15 | Access-control tests in CI | | |
| E16 | Error tracking | | |
| E17 | Uptime + /health | | |
| E18 | SLO | | |
| E19 | Feature flags | | |
| E20 | Backup restore tested | | |
| E21 | ADRs | | |
| E22 | Privacy (LGPD/GDPR) working | | |
| E23 | ◆ Threat model, SLSA build, Scorecard, SAST | | |
| E24 | ◆ Incident plan + MFA everywhere | | |

## 4. Attack results (Stage 13)

| # | Attack | Expected | Actual | Result |
|---|---|---|---|---|

## 5. Fixed in this session

| ID | Change | Commit |
|---|---|---|

## 6. Only you can do this (dashboards, keys, accounts)

- [ ] <e.g. Rotate RESEND_API_KEY at resend.com → API Keys, then update it in Vercel → Settings → Environment Variables>

## 7. Next three actions

1.
2.
3.
