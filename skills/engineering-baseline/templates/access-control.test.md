# Access-control test patterns (E15, S27 rows 1–5)

Build the list of protected routes from the Stage 0 entry-point map. Every protected route gets these four cases.

## Playwright (any web stack)
```ts
// tests/access-control.spec.ts
import { test, expect, request } from "@playwright/test";

const asAnon  = () => request.newContext();
const asUser  = (who: "a" | "b" | "admin") => request.newContext({ storageState: `tests/.auth/${who}.json` });

test("anonymous gets 401 on private API", async () => {
  const r = await (await asAnon()).get("/api/orders");
  expect([401, 302, 307]).toContain(r.status());
});

test("user A cannot read user B's order (IDOR)", async () => {
  const b = await asUser("b");
  const { id } = await (await b.post("/api/orders", { data: { item: "x", qty: 1 } })).json();
  const r = await (await asUser("a")).get(`/api/orders/${id}`);
  expect([403, 404]).toContain(r.status());
});

test("regular user cannot call admin routes", async () => {
  const r = await (await asUser("a")).get("/api/admin/users");
  expect(r.status()).toBe(403);
});

test("cron without secret is rejected", async () => {
  const r = await (await asAnon()).get("/api/cron/daily");
  expect(r.status()).toBe(401);
});
```

## pytest + httpx (FastAPI / Django / Flask)
```python
import pytest

@pytest.mark.parametrize("path", ["/api/orders", "/api/me", "/admin/dashboard"])
def test_anonymous_is_rejected(client, path):
    assert client.get(path).status_code in (401, 403)

def test_idor_blocked(client, token_a, token_b):
    oid = client.post("/api/orders", json={"item": "x", "qty": 1},
                      headers={"Authorization": f"Bearer {token_b}"}).json()["id"]
    r = client.get(f"/api/orders/{oid}", headers={"Authorization": f"Bearer {token_a}"})
    assert r.status_code in (403, 404)

def test_admin_requires_role(client, token_a):
    assert client.get("/admin/users", headers={"Authorization": f"Bearer {token_a}"}).status_code == 403
```

## Firestore rules (emulator)
```ts
import { assertFails, assertSucceeds, initializeTestEnvironment } from "@firebase/rules-unit-testing";
const env = await initializeTestEnvironment({ projectId: "demo-test", firestore: { rules: readFileSync("firestore.rules", "utf8") } });
const alice = env.authenticatedContext("alice").firestore();
await assertFails(alice.doc("users/bob").get());          // other user's data
await assertSucceeds(alice.doc("users/alice").get());     // own data
await assertFails(env.unauthenticatedContext().firestore().collection("orders").get());
```

## Guard test: every route calls auth (Next.js)
```ts
// Fails CI when someone adds a route without an auth call. Allowlist public routes explicitly.
import { globSync } from "glob"; import { readFileSync } from "fs";
const PUBLIC = new Set(["app/api/health/route.ts", "app/api/auth/[...nextauth]/route.ts"]);
test("every API route checks auth", () => {
  for (const f of globSync("app/**/route.ts")) {
    if (PUBLIC.has(f)) continue;
    expect(readFileSync(f, "utf8"), f).toMatch(/auth\(\)|requireUser|requireAdmin|verifySignature|CRON_SECRET/);
  }
});
```
