# Stage 9: Repository and code quality (E1–E6)

## E1: Predictable structure

```
README.md            # what it is, how to run locally, how to deploy (3 commands max)
CLAUDE.md / AGENTS.md# rules for AI agents: stack, commands, environments, never-do list
.env.example         # every variable name, no values
.gitignore           # .env*, node_modules, __pycache__, build output, *.keystore, *.jks
src/ or app/         # code
tests/               # tests
docs/adr/            # decisions (E21)
.github/workflows/   # CI (E9)
SECURITY.md          # how to report a vulnerability
```
- One project per repository, or a monorepo with `apps/*` and `packages/*`, never a mix.
- **No business data in Git:** spreadsheets, PDFs, CSV exports, database dumps, client files. They belong in Drive or a bucket. They bloat clones and usually contain personal data.
- Pinned runtime: `.nvmrc` / `engines`, `.python-version`, `runtime.txt`, `.tool-versions`.
- Exactly one package manager and lockfile.

## E2: README and agent instructions

- A new developer, or a new agent session, can run the project from the README alone.
- `CLAUDE.md` or `AGENTS.md` lists the stack, the install, test, lint and build commands, the environments and their URLs, and the **hard rules** (for example: "never run migrations against prod", "all DB access through `lib/db`", "every route calls `requireUser()`").

## E3: Lint and format

- TS/JS: Biome, or ESLint plus Prettier
- Python: Ruff (lint and format)
- Dart: `dart format` plus `flutter analyze`
- Kotlin: ktlint or detekt

Runs in pre-commit (E6) and CI (E9). Nobody argues style; the tool decides.

## E4: Strict types

- TypeScript: `"strict": true`. **No** `typescript.ignoreBuildErrors: true` or `eslint.ignoreDuringBuilds: true` in `next.config`. A hidden type error is a production bug waiting to happen.
- Python: type hints on public functions, with `mypy` or `pyright` on critical modules (auth, payments, data access).
- No new `any` / `# type: ignore` without a comment explaining why.

## E5: Conventional commits

`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`, `perf:`, `ci:`. One logical change per commit. This enables automatic changelogs and makes `git revert` safe.

## E6: Pre-commit hooks with secret scanning

Block secrets **before** they leave the machine.
```yaml
# .pre-commit-config.yaml (any language)
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.21.2
    hooks: [{ id: gitleaks }]
  - repo: https://github.com/astral-sh/ruff-pre-commit   # Python projects
    rev: v0.8.0
    hooks: [{ id: ruff }, { id: ruff-format }]
```
For Node, use lefthook or husky running `gitleaks protect --staged`, then lint-staged.
