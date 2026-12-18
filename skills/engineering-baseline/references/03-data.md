# Stage 4: Data (S3, S10)

## S3: Database protected

### Supabase / Postgres exposed to clients
- `ENABLE ROW LEVEL SECURITY` on **every** table in the exposed schemas, from the migration that creates it.
- Owner policies: `using (auth.uid() = user_id)` and `with check (auth.uid() = user_id)` on insert and update.
- FAIL: a table without RLS, `using (true)` on user data, an update policy without `with check`, or the `service_role` key anywhere in the client.
```sql
-- tables in public without RLS
select relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity;
```
- `security definer` functions: set `search_path` and check `auth.uid()` inside.
- Storage buckets: private by default, with policies on `storage.objects`.

### Firebase (Firestore, Realtime DB, Storage)
The rules **are** the backend. Read every `match` block.
- FAIL: `allow read, write: if true;`, `if request.time < timestamp.date(...)` (test mode), or `if request.auth != null` on private data, which lets **any** signed-in user read everyone's data.
- PASS: `allow read: if request.auth.uid == resource.data.ownerId;`. Creates validate the shape: `request.resource.data.keys().hasOnly([...])`, types and sizes. Updates can't change `ownerId` or role fields.
- Admin access comes from custom claims (`request.auth.token.admin == true`), not from a field in the user's own document.
- Test with the emulator (`@firebase/rules-unit-testing`). Turn on App Check for the web and mobile apps.

### Database reached only by your server (Neon, RDS, Cloud SQL, Mongo Atlas)
- The app connects with a **least-privilege** database user, not the owner or superuser.
- TLS required (`sslmode=require`). A strong password lives only in hosting secrets.
- Network: no `0.0.0.0/0` allowlist when the provider supports IP restrictions or private networking.

### Own server (VPS)
- The firewall denies everything by default. Allow 22 (SSH key only, no passwords, ideally IP-restricted), 80 (redirect only) and 443.
- **Database ports (5432, 3306, 27017, 6379) are never open to the internet.**
- Automatic security updates and fail2ban or an equivalent.

### Backups (also E20)
- Automatic daily backups or point-in-time recovery, with retention set.
- **A restore has been tested at least once**, with the date written down. An untested backup is a FAIL at L3 and above.

### Privacy by design (also E22)
- Collect only what the feature needs. Set retention periods. Users can export and delete their data.
- Sensitive data (health, biometrics, religion, precise location, children) is encrypted at rest at field level where feasible, with access logged.

## S10: Parameterized queries

- Use an ORM or query builder (Drizzle, Prisma, SQLAlchemy, Django ORM, Knex, the Supabase client) or placeholders (`$1`, `%s`, `?`, `:name`).
- **FAIL:** user input concatenated or interpolated into SQL.
```bash
grep -rnE 'f"[^"]*(SELECT|INSERT|UPDATE|DELETE|WHERE)|"\s*\+\s*\w+\s*\+\s*"\s*(AND|WHERE)|`[^`]*(SELECT|INSERT|UPDATE|DELETE)[^`]*\$\{' --include=*.{py,ts,js} .
grep -rnE 'sql\.raw\(|\$queryRawUnsafe|\$executeRawUnsafe|\.raw\(|text\(f"|execute\(f"|cursor\.execute\([^,]*%' --include=*.{py,ts,js} .
```
- Dynamic identifiers (column or table names, sort fields) come from an allowlist in code, never straight from input.
- NoSQL injection: never pass a raw request object as a Mongo filter (`{ $where }`, `{ $ne: null }` tricks). Validate its shape first (S6).
- Check the ORM version for known injection CVEs (stage 8).
