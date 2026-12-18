# Engineering Baseline

**Take any app, vibe-coded or not, to startup-grade before you launch.**

One skill for Claude Code and other AI coding agents. It walks your project through **14 stages**: **27 security checks** aligned with the OWASP Top 10:2025 and **24 engineering practices** that high-performing startups use (CI/CD, environments, tests, observability, backups, incident response, privacy, SLSA, DORA). Then it tries to break your app and hands you a scored report.

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
![Checks](https://img.shields.io/badge/checks-27%20security%20%2B%2024%20engineering-blue)
![OWASP](https://img.shields.io/badge/OWASP-Top%2010%3A2025-orange)

> 🇧🇷 [Leia em português](#português)

---

## Why

AI writes working code fast. It also forgets the boring parts that keep you out of the news: authorization on every route, rate limits, database rules, rotating a leaked key, a way to roll back. This skill is the senior engineer who checks all of it, every time, the same way.

- **Evidence-based.** Every check ends as PASS, FAIL, N/A or CAN'T VERIFY, with `file:line` or command output as proof.
- **Proportional.** Levels L1 (prototype) to L4 (money and sensitive data) decide how much applies.
- **It attacks, too.** Stage 13 tries IDOR, admin bypass, XSS, SQLi, login floods, fake uploads and tampered prices, then turns the access tests into CI tests.
- **Three modes:** `audit` (report only), `fix` (report, then fixes on a branch, one commit each), `new` (scaffold it right from commit one).
- **Stack-aware:** Next.js, Node/NestJS/Express, Python (FastAPI, Django, Flask, Streamlit), Supabase, Firebase, Postgres/Neon, Flutter, Android, static sites and cPanel hosting.
- **Lean context.** The main `SKILL.md` is a short map; each stage loads its own reference file only when needed.

## Install

### Claude Code (plugin)
```bash
claude plugin marketplace add christianrp45/engineering-baseline
claude plugin install engineering-baseline@engineering-baseline
```
Then, inside a project:
```
/engineering-baseline:baseline audit
```
Or just ask: *"Is this app ready to launch?"*, *"Run a security audit"* or *"Harden this project"*.

### Skill only (Claude Code, any project)
```bash
git clone https://github.com/christianrp45/engineering-baseline
cp -r engineering-baseline/skills/engineering-baseline ~/.claude/skills/
```

### Claude apps and other agents
`skills/engineering-baseline/` is a standard Agent Skill folder (`SKILL.md` plus resources). Zip it and upload it where your app accepts custom skills, or copy it into the skills directory of any agent that reads the `SKILL.md` format.

## The 14 stages

| # | Stage | Covers |
|---|---|---|
| 0 | Scope | stack, entry points, level L1–L4, mode |
| 1 | Automated scan | `scripts/scan.sh`: secrets and Git history, vulnerable deps, exposed files, debug flags, headers, raw SQL, XSS sinks |
| 2 | Secrets | S2 keys server-only · S11 env validated · S23 exposed files · S24 history · S25 rotation |
| 3 | Access | S1 auth + authorization (IDOR) · S5 password hashing · S9 admin · S15 cookies · S16 CSRF |
| 4 | Data | S3 RLS / Firebase rules / network / backups · S10 parameterized queries |
| 5 | Input/output | S6 server validation · S7 XSS · S20 debug off, fail closed |
| 6 | Transport | S4 HTTPS + HSTS · S12 rate limits · S13 CORS · S14 headers |
| 7 | Sensitive flows | S17 password reset · S18 uploads · S19 prices and payments |
| 8 | Supply chain | S21 vulnerable deps · S22 unused packages · E7 Dependabot |
| 9 | Repository | E1–E6 structure, README/CLAUDE.md, lint, strict types, commits, pre-commit secret scan |
| 10 | Delivery | E8–E12 protected main, CI, separate envs **and databases**, migrations, rollback |
| 11 | Tests | E13–E15 pyramid, regression tests, **access-control tests in CI** |
| 12 | Operations | S8 monitoring · E16–E24 error tracking, uptime, SLO, flags, backup restore, ADRs, LGPD/GDPR, threat model, SLSA, incident plan, MFA |
| 13 | Attack your own app | S26 review · S27 15 attacks with expected and actual results |
| 14 | Report | scorecard, fix-first list, what only you can do, next three actions |

## Run the scanner alone

```bash
bash skills/engineering-baseline/scripts/scan.sh /path/to/your/repo
```
It's read-only and finishes in seconds. It uses `gitleaks`, `osv-scanner`, `pip-audit`, `pnpm` or `npm` when they're installed, and falls back to `git` + `grep` otherwise. Every line is a lead; the skill confirms each one by reading the code.

## What's inside

```
skills/engineering-baseline/
├── SKILL.md                 # the 14-stage map (short)
├── references/00…12-*.md    # one file per stage, loaded on demand
├── scripts/scan.sh          # Stage 1 automated scan
└── templates/               # REPORT, ci.yml, dependabot.yml, SECURITY, INCIDENT, ADR,
                             # security-headers (8 platforms), access-control tests
commands/baseline.md         # /engineering-baseline:baseline [audit|fix|new] [path]
```

## Sources

The skill condenses public standards: the [OWASP Top 10:2025](https://owasp.org/Top10/2025/0x00_2025-Introduction/), OWASP ASVS, the [NIST SSDF](https://pages.nist.gov/nccoe-devsecops/executive-summary.html), [SLSA](https://openssf.org/tag/slsa), the OpenSSF Scorecard, the DORA research and the twelve-factor app.

## Contributing

Issues and PRs are welcome, especially new stack recipes (Rails, Laravel, Go, Rust, iOS), fewer false positives in `scan.sh`, and new attack rows for Stage 13. Keep `SKILL.md` short: details go in `references/`.

## License

MIT

---

## Português

**Leve qualquer app, feito com IA ou não, ao nível de uma startup antes de lançar.**

Uma skill para o Claude Code e outros agentes de programação. Ela passa o seu projeto por **14 etapas**:
- **27 checagens de segurança**, alinhadas ao OWASP Top 10:2025
- **24 práticas de engenharia** das startups de alta performance: CI/CD, ambientes separados, testes, monitoramento, backup, plano de incidente, LGPD, SLSA e DORA

Depois ela **tenta invadir o próprio app** e entrega um relatório com nota.

### Instalar no Claude Code
```bash
claude plugin marketplace add christianrp45/engineering-baseline
claude plugin install engineering-baseline@engineering-baseline
```
Dentro do projeto, digite `/engineering-baseline:baseline audit` ou peça *"meu app está pronto para lançar?"*. O Claude responde em português.

### Os três modos
- **audit:** só o relatório, sem mudar nada
- **fix:** relatório e depois as correções num branch, um commit por correção
- **new:** começa um projeto novo já no padrão certo

### Os 4 níveis
- **L1:** protótipo ou site estático
- **L2:** publicado, ainda sem usuários de fora
- **L3:** com usuários reais
- **L4:** com dinheiro, dados de saúde, biometria ou dados sensíveis

O nível define quanto da lista se aplica.

### O que ela confere

Chaves de API escondidas, autenticação de verdade e autorização em toda rota (sem IDOR), banco protegido (RLS e regras do Firebase), HTTPS com HSTS, hash de senhas, validação no servidor, XSS, monitoramento, rotas de admin trancadas, consultas parametrizadas, variáveis de ambiente, rate limit, CORS, cabeçalhos de segurança, cookies, CSRF, link de redefinição de senha que expira, upload limitado, preço e pagamento conferidos no servidor, debug desligado, dependências vulneráveis, pacotes sem uso, arquivos expostos, segredos no histórico do Git, troca de chaves vazadas, revisão completa e teste das proteções.

Na engenharia, confere: estrutura do repositório, CI, main protegida, ambientes com bancos separados, migrações, rollback, testes de acesso no CI, Sentry, uptime, backup restaurado de verdade, ADRs, LGPD funcionando, plano de incidente e MFA.
