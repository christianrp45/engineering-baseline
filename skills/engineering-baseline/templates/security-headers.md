# Security headers by platform (S4, S14)

Start the CSP in `Content-Security-Policy-Report-Only`, fix the violations, then enforce it. Adjust `connect-src`, `img-src` and `script-src` to the domains you actually use.

## Next.js (`next.config.ts`)
```ts
const csp = [
  "default-src 'self'",
  "script-src 'self' 'unsafe-inline'",   // move to nonces for a strict CSP: nextjs.org/docs/app/guides/content-security-policy
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: https:",
  "connect-src 'self'",
  "frame-ancestors 'none'", "object-src 'none'", "base-uri 'self'", "form-action 'self'",
].join("; ");
const securityHeaders = [
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains" },
  { key: "Content-Security-Policy", value: csp },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
  { key: "X-Frame-Options", value: "DENY" },
];
export default {
  poweredByHeader: false,
  async headers() { return [{ source: "/(.*)", headers: securityHeaders }]; },
};
```

## Vercel static (`vercel.json`)
```json
{ "headers": [{ "source": "/(.*)", "headers": [
  { "key": "Strict-Transport-Security", "value": "max-age=63072000; includeSubDomains" },
  { "key": "Content-Security-Policy", "value": "default-src 'self'; img-src 'self' data: https:; frame-ancestors 'none'; object-src 'none'; base-uri 'self'" },
  { "key": "X-Content-Type-Options", "value": "nosniff" },
  { "key": "Referrer-Policy", "value": "strict-origin-when-cross-origin" },
  { "key": "Permissions-Policy", "value": "camera=(), microphone=(), geolocation=()" }
]}]}
```

## Firebase Hosting (`firebase.json`)
```json
{ "hosting": { "headers": [{ "source": "**", "headers": [
  { "key": "Strict-Transport-Security", "value": "max-age=63072000; includeSubDomains" },
  { "key": "Content-Security-Policy", "value": "default-src 'self'; script-src 'self' https://www.gstatic.com https://apis.google.com; connect-src 'self' https://*.googleapis.com https://*.firebaseio.com; img-src 'self' data: https:; frame-ancestors 'none'; object-src 'none'" },
  { "key": "X-Content-Type-Options", "value": "nosniff" },
  { "key": "Referrer-Policy", "value": "strict-origin-when-cross-origin" }
]}]}}
```

## FastAPI / Starlette
```python
@app.middleware("http")
async def security_headers(request, call_next):
    r = await call_next(request)
    r.headers["Strict-Transport-Security"] = "max-age=63072000; includeSubDomains"
    r.headers["Content-Security-Policy"] = "default-src 'self'; frame-ancestors 'none'; object-src 'none'"
    r.headers["X-Content-Type-Options"] = "nosniff"
    r.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
    return r
```

## Express
```js
import helmet from "helmet";
app.disable("x-powered-by");
app.use(helmet({ hsts: { maxAge: 63072000, includeSubDomains: true } }));
```

## Apache / cPanel (`.htaccess`)
```apache
<IfModule mod_headers.c>
  Header always set Strict-Transport-Security "max-age=63072000; includeSubDomains"
  Header always set Content-Security-Policy "default-src 'self'; img-src 'self' data: https:; frame-ancestors 'none'; object-src 'none'"
  Header always set X-Content-Type-Options "nosniff"
  Header always set Referrer-Policy "strict-origin-when-cross-origin"
  Header always set Permissions-Policy "camera=(), microphone=(), geolocation=()"
</IfModule>
RedirectMatch 404 /\.(git|env)
```

## Nginx
```nginx
add_header Strict-Transport-Security "max-age=63072000; includeSubDomains" always;
add_header Content-Security-Policy "default-src 'self'; frame-ancestors 'none'; object-src 'none'" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
location ~ /\.(git|env) { deny all; }
server_tokens off;
```

## Verify
```bash
curl -sI https://your-site | grep -iE 'strict-transport|content-security|x-content-type|referrer-policy|permissions-policy|x-frame'
```
