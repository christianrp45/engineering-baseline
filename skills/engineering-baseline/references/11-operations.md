# Stage 12: Operations (S8, E16–E24)

## S8: Monitoring suspicious activity

Write **structured security events** to logs, as JSON with `event`, `user_id`, `ip`, `request_id` and `ts`:
- login failure and success, lockouts
- rate-limit hits (429)
- access denied (401/403), especially many from one IP or user
- admin actions
- password, email or MFA changes
- data exports and deletions
- webhook signature failures

Never log passwords, tokens, full card numbers, documents or health data.

**Alerts** (to phone or email), triggered by:
- a spike in 401/403/429
- many failed logins for one account
- an admin login from a new country or device
- a usage or budget spike on Firebase, Supabase, Vercel, AI APIs or cloud (often the first sign of abuse)

Turn on the provider's own alerts: GitHub secret scanning and Dependabot alerts, Google Cloud budget alerts, Supabase and Firebase usage alerts.

## E16: Error tracking

Use Sentry (or an equivalent) on the frontend and backend, with the `release` set to the commit SHA so you know which deploy broke. Scrub personal data before sending (`beforeSend`, `send_default_pii=False`).

## E17: Uptime and health

- A `/health` route that checks the app and the database.
- An external uptime monitor (UptimeRobot, Better Stack, Checkly) that alerts your phone.

## E18: A simple SLO

For example: "99.5% of requests succeed in under 1 second, measured monthly". When it's missed, the next cycle goes to reliability, not features.

## E19: Feature flags

Risky features ship turned off and are released gradually: Vercel Flags, PostHog, GrowthBook, or a simple database table. This separates deploying from releasing, and the off switch is your fastest rollback.

## E20: Backup restore tested

Daily automatic backups with 7–30 days of retention. **Restore once a quarter** into a scratch environment and write down the date and how long it took. Define your RPO (how much data you can lose) and RTO (how fast you must be back).

## E21: Architecture decision records

Every hard-to-reverse decision (database, auth provider, hosting, architecture style) gets a short `docs/adr/NNNN-title.md`: the context, the decision, the alternatives and the consequences. See `templates/ADR.md`.

## E22: Privacy (LGPD / GDPR)

- A published privacy policy and terms: what you collect, why, the legal basis, retention, and who you share with (processors such as hosting, email and analytics).
- Consent is recorded where it's the legal basis. Cookie consent applies when you use non-essential cookies.
- **Exporting and deleting a user's data both work and are tested.**
- Sensitive data (health, biometrics, religion, children, precise location) needs a DPIA (RIPD under the LGPD), data minimization, encryption and access logs.
- A contact for data subjects (DPO or controller email).
- Breach notification: in Brazil, notify the ANPD and the affected people within 3 business days of learning about a breach that may cause relevant harm. Under the GDPR, the supervisory authority within 72 hours.

## ◆ E23: Threat model, build integrity and code scanning (L4)

- **Threat model:** before a sensitive feature, write 10 lines using STRIDE (spoofing, tampering, repudiation, information disclosure, denial of service, elevation of privilege): what can go wrong, who would attack, and which control stops it. Keep it in an ADR.
- **SLSA build levels 1–2:**
  - build only in CI, never from a laptop to production
  - pin Actions by SHA
  - generate provenance for releases with `actions/attest-build-provenance`
  - use minimal, pinned base images
- **OpenSSF Scorecard:** `scorecard --repo=github.com/<owner>/<repo>` or the Scorecard Action. Fix the branch protection, token permissions, pinned dependencies and SAST checks.
- **SAST:** CodeQL (free for public repos) or Semgrep in CI.

## ◆ E24: Incident plan and account security (L4)

- `docs/INCIDENT.md` (see `templates/INCIDENT.md`):
  - who is alerted
  - how to put the site in maintenance mode
  - how to rotate **all** keys
  - how to roll back
  - who must be notified (users, the regulator)
  - a blameless post-mortem template
- **MFA on every account that can change production:** GitHub, hosting, cloud, the database provider, DNS registrar, email, payment provider. Use a password manager, no shared logins, and review access once a quarter.

## DORA metrics: are you getting better?

Measure monthly:
| Metric | Elite teams | Realistic solo target |
|---|---|---|
| Deployment frequency | on demand, several per day | several per week |
| Lead time, commit to production | under 1 day | under 1 day |
| Change failure rate | 0–15% | under 15% |
| Time to restore | under 1 hour | under 1 hour (needs E12) |
