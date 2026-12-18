# Incident Runbook

## 1. Contain (first 15 minutes)
- [ ] Who is on it: <name, phone>
- [ ] Maintenance mode: <how — feature flag / Vercel redirect / Cloud Run traffic to 0>
- [ ] Roll back: <how — Vercel "Promote" previous deployment / Cloud Run previous revision>
- [ ] Block the attacker: <WAF rule / IP block / disable the account / revoke the session secret>

## 2. Rotate every secret that could be exposed
| Secret | Where to rotate | Where to update |
|---|---|---|
| AUTH_SECRET | generate: `openssl rand -base64 32` | hosting env vars |
| DATABASE_URL | database provider → reset password | hosting env vars |
| <API key> | <provider dashboard> | hosting env vars |

## 3. Investigate
- Logs: <where>. Error tracking: <where>. Provider audit logs: <where>.
- What data, which users, what time window?

## 4. Notify
- Users affected: <template / channel>
- Brazil (LGPD): ANPD and affected data subjects within 3 business days when the incident may cause relevant risk or harm.
- EU (GDPR): supervisory authority within 72 hours.
- Payment provider / partners if their data or keys were involved.

## 5. Blameless post-mortem (within 5 days)
- **Summary:** what happened, impact, duration.
- **Timeline:** detection → containment → resolution (UTC).
- **Root cause:** the system condition, not the person.
- **What went well / what didn't.**
- **Actions:** each with an owner and a due date, linked to an issue.
