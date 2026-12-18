# Stage 10: Delivery (E8–E12)

High-performing teams in the DORA research deploy small changes often, from a main branch that is always releasable.

## E8: PR flow and a protected main

- Short-lived branches, measured in hours or days. Merge through a PR with squash. Main is always deployable.
- Branch protection on main:
  - require a PR
  - require CI to pass
  - block force-push and deletion
  - require linear history
- Solo developer? Still use PRs: they give you a checkpoint, a diff to review, and preview deploys. AI agents **always** work on a branch.
- Check: `gh api repos/{owner}/{repo}/branches/main/protection`. A 404 means there is no protection.

## E9: CI on every PR

Use `templates/ci.yml`. Fail fast, in this order:
1. install from the lockfile (`npm ci`, `pnpm install --frozen-lockfile`, `pip install -r` with pinned versions)
2. lint and format check
3. type check
4. tests
5. dependency audit, failing on critical or high
6. secret scan (gitleaks)
7. build

Target: under 10 minutes. Workflow `permissions: contents: read` by default. ◆ Pin third-party Actions by commit SHA.

## E10: Separate environments with separate databases

- Local → preview (one per PR; Vercel and Netlify do this automatically) → production.
- **Each environment has its own database.** Neon and Supabase have branching; on Firebase, use a separate dev project. Nobody runs migrations or tests against production.
- Each environment has its own secrets, stored in the hosting dashboard and never in files.
- FAIL: one database shared by dev and prod, or "we only have production".

## E11: Versioned migrations

- Schema changes go through Drizzle Kit, Prisma Migrate, Alembic, Django migrations or Supabase migrations, committed to Git and applied by the pipeline or a documented command. Never edit the schema by hand in the dashboard.
- Destructive changes happen in two deploys (expand and contract):
  1. Add the new column or table and write to both.
  2. Backfill the data.
  3. Switch reads to the new column.
  4. Drop the old one in a later deploy.
- Take a backup before any destructive migration in production.

## E12: Tested rollback

- There's a known way back to the previous version in under 5 minutes:
  - Vercel: promote the previous deployment
  - Cloud Run: route traffic to the previous revision
  - Docker: the previous image tag
- **It has been tested at least once**, with the date written down.
- Database migrations are backward-compatible with the previous app version (E11), so rolling back the code doesn't break.
