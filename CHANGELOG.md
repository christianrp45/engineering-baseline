# Changelog

## 1.0.0 — 2026-12-18
- First release: 14 stages, 27 security checks (S1–S27), 24 engineering practices (E1–E24).
- `scripts/scan.sh` automated Stage 1 scan (gitleaks, osv-scanner, pnpm/npm/pip-audit, grep fallbacks).
- Templates: report, CI, Dependabot, SECURITY.md, incident runbook, ADR, security headers, access-control tests.
- `/engineering-baseline:baseline` command with audit, fix and new modes.
