# Stage 8: Supply chain (S21, S22, E7)

Software supply chain failures are #3 in the OWASP Top 10:2025.

## S21: Vulnerable dependencies updated

Target: **zero critical and high** in production dependencies before launch.

| Stack | Command |
|---|---|
| npm | `npm audit --omit=dev` |
| pnpm | `pnpm audit --prod` |
| yarn | `yarn npm audit --environment production` |
| Python | `pip-audit -r requirements.txt` (or `pip-audit` inside the venv) |
| Poetry / uv | `pip-audit` after `poetry export` / `uv export` |
| Flutter / Dart | `osv-scanner --lockfile pubspec.lock` and `dart pub outdated` |
| Android / Gradle | `osv-scanner --lockfile gradle.lockfile`, or enable Dependabot |
| Go | `govulncheck ./...` |
| Anything | `osv-scanner -r .` |

How to work through the results:
- Read each critical and high advisory and check whether the vulnerable code path is reachable. An unreachable one is still worth fixing, but at lower priority.
- **Patch** and **minor** bumps: apply them, then run lint, types, tests and the build.
- **Major** bumps (ORM, framework, auth library) are a separate PR with full testing. Never mix them with other changes.
- A transitive dependency without a fixed parent can be pinned with `overrides` (npm), `pnpm.overrides` or `resolutions`. Remove the pin once the parent catches up.
- Framework-level RCE or auth bypass in Next.js, Auth.js, Django or similar is **CRITICAL**: fix it today or take the app offline.
- Abandoned project (no commits in more than a year, critical CVEs, still deployed): update it or **take it down**. A forgotten deploy is an open door.

## S22: Unused packages removed

```bash
npx knip                # Node/TS: unused deps, files and exports
npx depcheck            # Node alternative
deptry .                # Python
```
- Remove dead packages, dead scripts and leftover lockfiles. **Exactly one lockfile per package manager** (no `package-lock.json` next to `pnpm-lock.yaml`).
- Before adding any new package, ask: does the platform or an existing dependency already do this? Check its maintenance (recent commits, downloads, OpenSSF Scorecard) and watch for typosquats.

## E7: Automated updates

Add `.github/dependabot.yml` (`templates/dependabot.yml`) or Renovate:
- security updates on
- weekly grouped version updates, so it doesn't turn into noise
- an entry for each ecosystem in the repo: npm, pip, pub, gradle, github-actions, docker

CI (E9) runs on every update PR. Merge green patch and minor updates weekly.
