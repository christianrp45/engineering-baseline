# Stage 11: Tests (E13–E15)

## E13: A test pyramid sized to the risk

- **Many unit tests** on business logic: prices, discounts, permissions, validation, calculations, parsers.
- **Some integration tests:** API plus a real database (a test container or a database branch), auth included.
- **A few end-to-end tests** (Playwright) on the flows that make or lose money: signup, login, the core action, checkout.
- Coverage is a thermometer, not a target. Aim for full coverage of critical modules (auth, payments, data access), not 100% everywhere.
- Tests run in CI (E9) and are deterministic: no reliance on real external APIs, no sleeps.

## E14: A regression test for every bug fix

Each `fix:` commit adds a test that fails without the fix. That's how a bug stays fixed.

## E15: Access-control tests in CI

These are the automated form of stage 13 and the most valuable tests a small team can write. For every protected resource:
- anonymous request → 401 or a redirect
- user A requests user B's resource → 403 or 404
- a regular user calls an admin route → 403
- a cron or webhook without its secret or signature → 401

See `templates/access-control.test.md` for Playwright, pytest and Jest/Vitest patterns.

Generate the list of cases from the entry-point map in stage 0, so new routes are noticed. Consider a test that fails when a route file has no auth call.
