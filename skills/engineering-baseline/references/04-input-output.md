# Stage 5: Input and output (S6, S7, S20)

## S6: Forms validated on the server

Client-side validation is for the user's experience. The **server** is the lock.
- TypeScript: zod or valibot on every route and action input. NestJS: `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true })`. Python: pydantic models (FastAPI does this natively), Django forms or serializers.
- Firebase: the rules validate shape, type and size (see S3).
- Allowlist, never blocklist: enums for choices, `.max()` on every string and array, numeric ranges, and `.strict()` to reject unknown keys.
- Validate **path and query params** too, not just the body.
- FAIL: `await req.json()` used directly, `request.form["x"]` without checks, or an `any`-typed body.

```ts
const Input = z.object({
  title: z.string().trim().min(1).max(120),
  qty: z.number().int().min(1).max(99),
}).strict();
const parsed = Input.safeParse(await req.json());
if (!parsed.success) return Response.json({ error: "Invalid input" }, { status: 400 });
```

## S7: XSS protection

**Sinks to search:**
```bash
grep -rnE 'innerHTML|outerHTML|insertAdjacentHTML|dangerouslySetInnerHTML|document\.write|v-html|\{@html|unsafe_allow_html=True|\|safe|mark_safe|Markup\(' .
```
For each hit, trace where the value comes from. If any part comes from a user, the database, an external API or an **LLM**, it must go through DOMPurify (JS), `bleach` / `nh3` / `html.escape` (Python), or be replaced by `textContent`.
- Markdown from users or AI: use a renderer with raw HTML disabled, or sanitize its output.
- URLs from users in `href` or `src`: allow only `https:` (block `javascript:` and `data:`).
- Keep `React` / `Vue` / `Jinja` autoescaping on. Never turn it off globally.
- Keep sanitizer versions current (DOMPurify has had bypass CVEs).
- CSP (S14) is the second line of defense.

## S20: Debug off in production, errors generic, fail closed

- **Python:**
  - `DEBUG = False` (Django), no `app.run(debug=True)` and no `uvicorn --reload` in production.
  - FastAPI `docs_url` and `openapi_url` are `None` in production, or the docs sit behind auth.
- **Node / Next:**
  - `NODE_ENV=production` and no `productionBrowserSourceMaps: true`.
  - No stack traces in API responses.
  - Remove `console.log` of tokens and personal data.
- **Android:** `debuggable false` and `minifyEnabled true` in release builds, no `Log.d` with tokens, `allowBackup="false"` for sensitive apps.
- **Flutter:** use `--release` and `--obfuscate --split-debug-info` for production builds.
- **Streamlit:** `client.showErrorDetails = false` in production.
- **Errors:** the client sees a generic message plus a request id; the full detail goes only to server logs or error tracking.
- **Fail closed:** an exception in an auth, payment or permission path must **deny**, never allow. OWASP 2025 lists this as a new category: *Mishandling of Exceptional Conditions*.
```ts
// FAIL: an error in the check falls through to "allowed"
try { if (!(await isMember(u, g))) return deny(); } catch { /* ignore */ }
return allow();
```
