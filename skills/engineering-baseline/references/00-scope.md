# Stage 0: Scope

Do this in a few minutes. It decides which of the other stages matter.

## 1. Detect the stack

| Look for | Means |
|---|---|
| `next.config.*`, `app/`, `pages/` | Next.js (check the version: App Router, Server Actions, middleware/proxy) |
| `package.json` with `express`, `fastify`, `hono`, `@nestjs/core` | Node API |
| `requirements.txt` / `pyproject.toml` with `fastapi`, `django`, `flask`, `streamlit` | Python app |
| `firebase.json`, `firestore.rules`, `storage.rules` | Firebase (the rules are the backend security) |
| `supabase/`, `@supabase/supabase-js` | Supabase (RLS is the backend security) |
| `drizzle.config.*`, `prisma/schema.prisma`, `alembic/` | ORM and migrations |
| `pubspec.yaml` | Flutter |
| `build.gradle(.kts)`, `AndroidManifest.xml` | Android |
| only `*.html` + assets | static site |
| `vercel.json`, `render.yaml`, `Dockerfile`, `cloudbuild.yaml`, `Procfile`, `.htaccess` | hosting |
| `stripe`, `mercadopago`, `asaas`, `pagar.me`, `paddle`, `lemonsqueezy` | payments, so stage 7 is mandatory |

## 2. Map the entry points

List every way in. That list is the attack surface stages 3 and 13 will test.

```bash
# Next.js App Router API routes and server actions
find app -name 'route.ts' -o -name 'route.js' | sort
grep -rl '"use server"' app lib src 2>/dev/null
# FastAPI / Flask / Django
grep -rnE '@(app|router)\.(get|post|put|patch|delete)|@app\.route|path\(' --include=*.py .
# Express / Nest
grep -rnE '\.(get|post|put|patch|delete)\(|@(Get|Post|Put|Patch|Delete)\(' --include=*.ts --include=*.js src
# Admin, cron, webhooks
grep -rniE 'admin|cron|webhook' --include=*.{ts,js,py} -l .
```

## 3. Classify

- **Public repo?** Then anything ever committed counts as published. Stage 2 history scanning becomes critical.
- **Level:**
  - L1: prototype or static site
  - L2: deployed, no outside users
  - L3: real users
  - L4: money, health, biometrics, minors, or location history
- **Data types held:** none, emails, personal data, sensitive data, payment data.

## 4. Write the scope block

Start the report with this block (see `templates/REPORT.md`):

```
Project: <name>   Repo: public|private   Level: L1–L4   Mode: audit|fix|new
Stack: <frontend> / <backend> / <db> / <auth> / <payments> / <hosting>
Entry points: <n> API routes, <n> server actions, <n> admin pages, <n> webhooks, <n> crons
Data: <types>
```
