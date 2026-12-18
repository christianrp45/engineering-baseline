# Stage 2: Secrets (S2, S11, S23, S24, S25)

## S2: API keys hidden

**Rule:** a secret lives only on the server: an API route, server action, serverless or edge function, or the backend. The browser bundle and the mobile app only hold keys that are **public by design**, such as the Supabase anon key, the Firebase web apiKey, the reCAPTCHA site key, or a Stripe publishable key.

**Check:**
```bash
# Secrets referenced in client code (Next: files with "use client", components/, public/)
grep -rnE 'process\.env\.[A-Z_]*(SECRET|KEY|TOKEN|PASSWORD)' --include=*.{ts,tsx,js,jsx} . | grep -v NEXT_PUBLIC_
grep -rnE 'NEXT_PUBLIC_[A-Z_]*(SECRET|PRIVATE|SERVICE_ROLE)' .        # public prefix on a private value = FAIL
grep -rnE 'service_role|sk_live_|sk_test_|AKIA[0-9A-Z]{16}|-----BEGIN' --include=*.{ts,tsx,js,jsx,html,dart,kt} .
```
- Any call to a paid or third-party API that sends a credential from the browser is a **FAIL**. Proxy it through your own server route.
- Public keys still need **restrictions**. Restrict Google, Firebase and Maps keys by HTTP referrer, Android package or SHA-1, and by API in the Google Cloud Console. If you can't see the console, mark `CAN'T VERIFY`.
- Mobile: anything in the APK or IPA can be extracted. No secret goes in `BuildConfig`, `strings.xml` or Dart constants.

## S11: Environment variables validated

**Rule:** the app refuses to start when a required variable is missing. A missing secret must never turn a check into a no-op (fail open).

```ts
// env.ts: imported first on the server
import { z } from "zod";
export const env = z.object({
  DATABASE_URL: z.string().url(),
  AUTH_SECRET: z.string().min(32),
  CRON_SECRET: z.string().min(32),
}).parse(process.env);
```
```python
# settings.py
from pydantic_settings import BaseSettings
class Settings(BaseSettings):
    database_url: str
    admin_token: str
settings = Settings()  # raises at boot if missing
```
**FAIL patterns:**
- `if (process.env.CRON_SECRET && header !== ...)`, which is open when the variable is unset
- `os.getenv("X", "dev-default")` for a secret

Also check:
- `.env.example` is committed with names only.
- `.env*` is in `.gitignore` (except `.env.example`).
- Different values per environment: dev, preview and prod.

## S23: No exposed files

```bash
git ls-files | grep -iE '(^|/)\.env($|\.)|\.pem$|\.key$|\.p12$|\.pfx$|\.keystore$|\.jks$|id_rsa|service-account.*\.json|credentials.*\.json|\.sqlite3?$|\.db$|\.sql$|dump|backup|\.bak$|\.zip$'
git ls-files | grep -iE '\.(xlsx|csv|pdf)$'   # business or customer data does not belong in Git
```
On the live site, each of these must return 404 or 403:
```
/.env  /.git/config  /.git/HEAD  /backup.zip  /db.sql  /phpinfo.php  /.DS_Store  /server-status  /*.map (in production)
```
For static hosting, exclude internal files from deploys with `.vercelignore`, the firebase.json `"ignore"` list, or `.htaccess` deny rules.

## S24: Git history scanned

Deleting a file does not delete it from history.
```bash
gitleaks git . --redact --report-path gitleaks-history.json   # every commit
gitleaks dir . --redact                                        # working tree, including uncommitted files
```
If gitleaks isn't installed, use `trufflehog git file://. --only-verified`, or as a last resort `git log -p | grep -nE 'sk_live|AKIA|-----BEGIN|password\s*='`.

**Triage each hit:**
- real or a test fixture
- public by design (Firebase apiKey) or private
- still valid or already expired (for a JWT, decode the payload and read `exp`)

A private secret in a **public** repo's history counts as **leaked**.

## S25: Compromised keys revoked and rotated

For every real leaked secret, in this order:
1. **Revoke or regenerate it at the provider.** Rewriting history without rotating does nothing, because clones and forks keep the old value.
2. Update the value in hosting (`vercel env rm/add`, Firebase config, Cloud Run secrets) and redeploy.
3. Prove the old value is dead, for example with a request using it that now gets 401.
4. Optionally purge the history (`git filter-repo --invert-paths --path <file>`), only with the owner's consent, followed by a force-push.
5. Check the provider's logs for use between the leak date and the rotation.

The agent usually can't reach the provider dashboards. List each key with the exact page where it is rotated, and mark it `CAN'T VERIFY` until the user confirms.
