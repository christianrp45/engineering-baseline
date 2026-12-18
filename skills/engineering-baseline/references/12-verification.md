# Stage 13: Attack your own app (S26, S27)

Reading code finds most bugs. Trying to break the app finds the ones that matter. Run these against **local or preview, never production**, unless the owner explicitly says so.

## S26: Complete security review

Go through S1–S25 with evidence for each. For projects with AI-agent config (`.claude/`, `.cursor/`, MCP servers, hooks), also review it:
- no secrets in config files
- no unrestricted shell permissions
- no hooks that interpolate untrusted input into shell commands
- no MCP servers you don't recognize

`npx ecc-agentshield scan .` automates part of this when it is available.

## S27: Test the protections and report what you found

Create two normal test users (A and B) and one admin. Then:

| # | Attack | Expected |
|---|---|---|
| 1 | Call every API route and server action **without a session** | 401 or a redirect, never data |
| 2 | As A, request B's resources by changing ids in the URL, query or body | 403 or 404 |
| 3 | As A, update or delete B's resource | 403 or 404, data unchanged |
| 4 | As A, call every admin route | 403 |
| 5 | Call cron and webhook routes without the secret or signature, or with a bad one | 401 |
| 6 | Send `<img src=x onerror=alert(1)>` and `<script>alert(1)</script>` in every text field, then view the page | rendered as text |
| 7 | Send `' OR '1'='1' --` and `{"$ne": null}` in search, login and filters | 400, or treated as a literal |
| 8 | Send 100 login requests in 60 seconds | 429 after the limit |
| 9 | Upload an `.html` or `.svg` renamed to `.png`, and a file over the limit | rejected |
| 10 | Change `price`, `amount`, `quantity` (negative, zero, huge) or `userId` in a checkout or points request | ignored, server total unchanged |
| 11 | Replay the same payment webhook twice | processed once |
| 12 | Request a password reset twice, then use the first link, then reuse the second | first rejected, second works once |
| 13 | Request `/.env`, `/.git/config`, `/admin` and source maps on the deployed site | 404 or 403 |
| 14 | `curl -sI` the site | HSTS, CSP, nosniff, Referrer-Policy present |
| 15 | Send a request with `Origin: https://evil.example` to the API | no permissive CORS headers |

Tools:
- `curl`
- Playwright (`request.newContext()` with different storage states for A, B and the admin)
- pytest with `httpx.AsyncClient`
- ◆ for L4, a passive OWASP ZAP baseline scan: `docker run -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t <preview-url>`

**Make it permanent:** rows 1–5 become access-control tests in CI (E15).

Record every attempt in the report with the request, the expected result and the actual result. A row that fails is a FAIL on the matching S-item, with severity.
