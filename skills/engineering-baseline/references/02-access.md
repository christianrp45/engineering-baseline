# Stage 3: Access (S1, S5, S9, S15, S16)

Broken access control is #1 in the OWASP Top 10:2025. Spend the most time here.

## S1: Real authentication and authorization

**Authentication.** Use a proven provider: Auth.js/NextAuth, Supabase Auth, Firebase Auth, Clerk, Auth0, or Django's built-in auth. Hand-rolled login is a FAIL unless it is reviewed line by line.
- Sessions expire: an absolute lifetime plus an idle timeout. Logout invalidates the session on the server, not just on the client.
- Login errors are generic ("wrong email or password") and the timing is the same whether or not the user exists.
- Lockout or backoff after repeated failures (together with S12).
- ◆ L4 and every admin account: MFA available or required.

**Authorization on every entry point.** Middleware is not enough. Every route, server action and resolver checks:
1. **Who** is calling. Read the session on the server; never trust a `userId` sent in the body or query.
2. **Whether they own or may access this resource.**

```ts
// FAIL: IDOR, any logged-in user can read any order
const order = await db.query.orders.findFirst({ where: eq(orders.id, params.id) });

// PASS: scoped to the owner
const session = await auth();
if (!session?.user) return new Response("Unauthorized", { status: 401 });
const order = await db.query.orders.findFirst({
  where: and(eq(orders.id, params.id), eq(orders.userId, session.user.id)),
});
if (!order) return new Response("Not found", { status: 404 }); // 404, not 403, so the id isn't confirmed
```
**How to check:**
- List every entry point from stage 0.
- For each one that takes an id (`[id]`, `?id=`, `{user_id}`, body ids), find the ownership or membership check **before** the read or write. No check means FAIL HIGH. If the data is personal or money-related, it's CRITICAL.
- Server Actions are public HTTP endpoints. Each one needs its own session and ownership check.
- Endpoints that use a `userId` from the request body to award points, credits or roles are a FAIL.

## S5: Password hashing

N/A when the app stores no passwords (social login, magic link, or a provider that handles it).
- Use **argon2id** (preferred) or **bcrypt with cost 12 or more**, or scrypt.
- FAIL: MD5, SHA-1, plain SHA-256 or SHA-512, a home-made salt+hash, reversible encryption, or plaintext.
- Minimum length 8, accept at least 64 characters, optionally check against breached passwords (HIBP k-anonymity API).
- Never log passwords, not even on failed logins.

## S9: Admin routes locked

- The role or admin flag is checked **on the server** in every admin route and action. A hidden button or a client-side `if (isAdmin)` is not a lock.
- The role comes from the database or a signed token claim, never from a cookie or field the user can edit.
- An admin token travels in a header or an httpOnly cookie, **never in the URL** (`?token=`, `?t=`). URLs end up in logs, browser history and Referer headers.
- Compare secrets in constant time: `crypto.timingSafeEqual` or `hmac.compare_digest`.
- Every admin action writes an audit log entry (S8).
- A static `admin.html` is fine **only if** the data behind it is protected server-side: Firestore rules, RLS, or an API with a role check. Confirm by reading those rules.
- ◆ Admin accounts use MFA. Consider an IP allowlist or a separate subdomain.

## S15: Session cookies protected

- `HttpOnly; Secure; SameSite=Lax` (or `Strict`), with `Path=/`. Use the `__Host-` prefix where possible.
- Session tokens never go in `localStorage` or `sessionStorage`, where any XSS can read them.
- Check the framework config. Auth.js sets this by default in production; confirm `useSecureCookies` isn't forced off. Check `SESSION_COOKIE_SECURE` (Django) and the `cookie` options in Express.

## S16: CSRF protection

- **Next.js Server Actions** compare `Origin` with `Host`. Check that `serverActions.allowedOrigins` isn't wide open.
- **Auth.js** endpoints have built-in CSRF tokens.
- Custom API routes that change state with cookie auth need `SameSite=Lax/Strict` **and** an `Origin`/`Referer` check, or a CSRF token.
- Classic form apps (Django, Flask-WTF, Laravel, Rails) keep the framework CSRF middleware on. A `csrf_exempt` without a reason is a FAIL.
- An API authenticated only by an `Authorization: Bearer` header and no cookies has no CSRF risk, so mark it N/A. CORS (S13) still applies.
- Never change state on `GET`.
