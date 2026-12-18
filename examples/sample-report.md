# Engineering Baseline Report: acme-shop (sample)

> A fictional project, used to show what the skill produces.

```
Date: 2026-12-18   Mode: audit   Level: L3   Repo: public
Stack: Next.js 16 (App Router) / Server Actions / Neon Postgres via Drizzle / Auth.js / Stripe / Vercel
Entry points: 38 API routes · 22 server actions · 4 admin pages · 1 webhook · 3 crons
Scorecard: Security 17/25 applicable  ·  Engineering 9/22 applicable
```

## 1. Fix first

| # | ID | Severity | Finding | Evidence | Fix |
|---|---|---|---|---|---|
| 1 | S21 | CRITICAL | next 16.0.10 has unauthenticated RCE in the image optimizer | `pnpm audit --prod`: GHSA-… | Upgrade `next` to ≥16.4.1 and `next-auth` to ≥5.0.0-beta.32 |
| 2 | S1 | HIGH | Any signed-in user can read any order by changing the id (IDOR) | `app/api/orders/[id]/route.ts:12` queries by id only | Add `eq(orders.userId, session.user.id)` to the `where` |
| 3 | S11 | HIGH | Token signing falls back to a hard-coded secret when `AUTH_SECRET` is unset | `lib/token.ts:9` `process.env.AUTH_SECRET ?? "dev-secret"` | Validate env with zod at boot; remove the fallback |
| 4 | S19 | HIGH | Checkout trusts `amount` from the request body | `app/actions/checkout.ts:31` | Compute the total from the DB; confirm only through the Stripe webhook |
| 5 | S12 | MEDIUM | No rate limit on login or the AI endpoint | no limiter found (scan) | `@upstash/ratelimit` on `/api/auth/*` and `/api/ai/*` |
| 6 | E10 | MEDIUM | Dev and prod share one database | `.env.example` + Neon has only `main` | Create a Neon `dev` branch; point preview and local at it |

## 2. Security scorecard (excerpt)

| ID | Check | Status | Evidence / note |
|---|---|---|---|
| S2 | API keys hidden | PASS | no secrets in client code; Stripe publishable key only |
| S3 | Database protected | PASS | Neon is reached only by the server, with a least-privilege role and `sslmode=require` |
| S5 | Password hashing | N/A | Google and magic-link login only |
| S14 | Security headers | FAIL (LOW) | 4/6 present; CSP and HSTS missing in `next.config.ts` |
| S24 | Git history scanned | PASS | gitleaks: 1 hit, an expired Vercel OIDC token (exp 2026-07-20) |
| S25 | Keys rotated | CAN'T VERIFY | `RESEND_API_KEY` was in history; confirm rotation at resend.com → API Keys |

## 4. Attack results (excerpt)

| # | Attack | Expected | Actual | Result |
|---|---|---|---|---|
| 2 | User A reads user B's order `/api/orders/42` | 403/404 | 200 with B's data | **FAIL → S1** |
| 8 | 100 logins in 60 s | 429 | 100 × 401 | **FAIL → S12** |
| 10 | Checkout with `amount: 1` | server total | charged 1 | **FAIL → S19** |
| 13 | GET `/.env` on production | 404 | 404 | PASS |

## 6. Only you can do this

- [ ] Rotate `RESEND_API_KEY` (resend.com → API Keys), then update it in Vercel → Settings → Environment Variables and redeploy.
- [ ] Turn on branch protection: GitHub → Settings → Branches → `main` → require PR + status checks.

## 7. Next three actions

1. Upgrade `next` and `next-auth` today (#1).
2. Fix the IDOR and the checkout amount, and add access-control tests to CI (#2, #4, E15).
3. Remove the secret fallbacks and validate env at boot (#3).
