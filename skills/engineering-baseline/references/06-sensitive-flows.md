# Stage 7: Sensitive flows (S17, S18, S19)

## S17: Password reset link that expires

N/A if a provider handles it (Firebase, Supabase, Clerk, Auth0). In that case, check the provider's expiry setting and email template, and mark the item `CAN'T VERIFY` if you can't see the dashboard.

If you build it yourself, the token must be:
- **Random:** `crypto.randomBytes(32).toString("base64url")` or `secrets.token_urlsafe(32)`. Never a JWT of the email, a timestamp, or a sequential id.
- **Stored hashed:** SHA-256 of the token in the database, never the token itself.
- **Short-lived:** 15–60 minutes.
- **Single use:** deleted or marked used on success. Requesting a new one invalidates the old ones.
- **Identical response** whether or not the email exists ("If the account exists, we've sent a link").
- Rate-limited (S12).

After a reset, **end all other sessions** and notify the user by email. The link uses `https://` on your own domain, built from configuration, never from the request's `Host` header (that's host-header injection).

## S18: Upload limits on type and size

- **Size limit on the server:** multer `limits.fileSize`, a FastAPI size check while streaming, Next route `bodySizeLimit`, Firebase Storage rules `request.resource.size < 5 * 1024 * 1024`, or Supabase bucket `file_size_limit`.
- **Type by content (magic bytes),** not by extension or the client's `Content-Type`. Use `file-type` (Node) or `python-magic` / `filetype` (Python) against an allowlist.
- **Rename** the file to a UUID and drop the user's filename from paths.
- **Store outside the web root,** in a bucket with private access and signed URLs. Never execute or `include` an uploaded file.
- **SVG and HTML uploads are XSS.** Block them, sanitize SVG, or serve them with `Content-Disposition: attachment` from a separate domain.
- Images: re-encode them (sharp, Pillow) to strip EXIF metadata, including GPS location.
- ◆ Run a malware scan on files that other users will download.

```
// Firebase Storage rules
allow write: if request.auth != null && request.auth.uid == userId
  && request.resource.size < 5 * 1024 * 1024
  && request.resource.contentType.matches('image/(png|jpeg|webp)');
```

## S19: Prices and payments checked on the server

- **The server computes the price** from the database: product, quantity, coupon and shipping. Any `price`, `amount`, `total` or `discount` sent by the client is ignored.
- **Payment is confirmed only by the provider's webhook with a verified signature** (`stripe.webhooks.constructEvent`, the Mercado Pago `x-signature` HMAC, the Asaas token header). The "success" redirect page is never proof of payment.
- **Idempotency:** store the provider's event or payment id and process each one only once. Send idempotency keys when creating charges.
- Reconcile amount **and** currency in the webhook against the order in the database.
- Order state changes only through allowed transitions (`pending → paid → fulfilled`). The client can't set `status`.
- **The same rules apply to anything worth money:** credits, points, XP, coupons, referral rewards, free trials. A client-supplied `userId` or amount must never award value.
- Never store card data. Use the provider's hosted fields or checkout (this keeps you out of PCI scope).
- Test it with a request that changes the price or the quantity to a negative number, and with a replayed webhook.
