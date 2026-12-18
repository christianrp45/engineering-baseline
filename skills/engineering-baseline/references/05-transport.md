# Stage 6: Transport and browser (S4, S12, S13, S14)

## S4: HTTPS enforced

- HTTP redirects to HTTPS (301). Vercel, Netlify, Firebase Hosting, Cloud Run and Render do this for you; shared hosting needs `.htaccess`.
- **HSTS** is sent: `Strict-Transport-Security: max-age=63072000; includeSubDomains` (add `preload` only once every subdomain is ready for HTTPS). Platforms give you HTTPS, but **you** add HSTS.
- No mixed content: every asset and API call uses `https://`.
- Mobile: Android `usesCleartextTraffic="false"` or a network security config without cleartext; iOS keeps ATS on.
- APIs called by your app reject plain HTTP.

```apache
# .htaccess (Apache / cPanel / HostGator)
RewriteEngine On
RewriteCond %{HTTPS} !=on
RewriteRule ^ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
Header always set Strict-Transport-Security "max-age=63072000; includeSubDomains"
```

## S12: Rate limiting

Limit by IP **and** by user or account on:
- login, signup, password reset, OTP and magic link
- anything that sends email or SMS
- search and expensive queries
- **AI or LLM endpoints**, which cost money per call
- uploads
- every proxy to a paid third-party API

Implementation notes:
- **Serverless (Vercel, Cloud Run, Lambda):** keep the counter in shared storage (Upstash Ratelimit, Vercel KV/Redis, or a database table). An in-memory counter resets per instance and does almost nothing there.
- FastAPI: slowapi with Redis storage. Express: `express-rate-limit` with a Redis store. Django: `django-ratelimit`.
- Firebase: App Check plus quotas, and Cloud Functions with `maxInstances`. Set budget alerts.
- Return `429` with `Retry-After`. Log hits (S8).
- Also cap per-user **cost**, for example AI tokens per day, not only request counts.

## S13: Strict CORS

- Allow only your own origins, listed exactly. **Never** `Access-Control-Allow-Origin: *` together with credentials, and never echo the request's `Origin` back unchecked.
- If the API is only called by your own site on the same origin, **don't add CORS at all**. Having none is the safe default.
```python
app.add_middleware(CORSMiddleware, allow_origins=["https://app.example.com"],
                   allow_credentials=True, allow_methods=["GET","POST"], allow_headers=["Content-Type","Authorization"])
```
- FAIL: `allow_origins=["*"]` with `allow_credentials=True`, a regex like `.*\.vercel\.app` (anyone can deploy there), or `origin: true` in Express `cors()`.

## S14: Security headers

Every HTML response should send:
```
Strict-Transport-Security: max-age=63072000; includeSubDomains
Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; connect-src 'self' https://<your-apis>; frame-ancestors 'none'; object-src 'none'; base-uri 'self'; form-action 'self'
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=()
X-Frame-Options: DENY            # legacy browsers; CSP frame-ancestors covers modern ones
Cross-Origin-Opener-Policy: same-origin
```
- Roll out CSP as `Content-Security-Policy-Report-Only` first, fix the violations, then enforce it. Next.js with inline scripts needs a nonce (see the Next docs on CSP).
- Snippets for each platform: `templates/security-headers.md`.
- Check the live site: `curl -sI https://site | grep -iE 'strict-transport|content-security|x-content-type|referrer-policy|permissions-policy|x-frame'`, or use securityheaders.com.
- Remove headers that give the stack away (`X-Powered-By`, `Server` versions): `poweredByHeader: false` in Next, `app.disable('x-powered-by')` in Express.
