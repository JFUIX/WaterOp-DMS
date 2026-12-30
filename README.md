# WaterOp-DMS | Water distribution management

**Application URL:** Not yet confirmed for public use. [Source repository](https://github.com/JFUIX/WaterOp-DMS).

The successful GitHub Pages workflow publishes repository content; it does not deploy the Cloudflare Worker application. The Cloudflare hosting metadata still contains `REPLACE_WITH_NEW_PROJECT_ID`, and no verified public service URL is recorded here. Do not treat the GitHub Pages project page as the running SaaS.

Owner-operated, multi-tenant water distribution and refill shop SaaS. Customer accounts, delivery, shop refills, inventory, worker cash and bottle reconciliation, reporting and subscriptions. No worker login required.

## Detailed edition

Use the detailed edition to review deliveries, worker settlements and customer balances separately.

For a local walkthrough, use a sample customer and record one delivery. Compare the outstanding balance and bottle count with the customer ledger before recording a payment. Keep this exercise on the disposable local database.

## Development and verification

Use Node.js 24 and run:

```
npm test
npm run build
npm run validate
npm run dev
```

The local preview uses a disposable SQLite fixture with mock identity; it is not production authentication. The public deployment runs on managed Cloudflare Workers with D1 via ChatGPT Sites. The trusted Sites dispatch controls identity headers: **do not deploy this worker directly on a public standalone Worker without replacing this identity integration with verified authentication**.

## Deployment

This fresh repository is deliberately unbound from the existing production project. Set a new project ID in `.openai/hosting.json`, provision a separate DB binding, preserve SQL migration history, and configure verified authentication before publishing. Do not reconnect this copy to the production database without a separately approved migration. Production source is mirrored in the GitHub repository; the GitHub verification workflow validates builds, but deployment is an explicit managed publish. Configure the Actions repository variable `WATEROP_PUBLIC_URL` to the current public origin for scheduled health monitoring. Never commit production credentials, backups or customer data.

Historical server settings `AQUAFLOW_ADMIN_EMAIL` and `AQUAFLOW_BILLING_MODE` are intentionally unchanged for continuity. Owner administration binds to the verified stable visitor ID. The legacy workspace is preserved. Subscription mode is `trial_manual` (14-day trial, administrator-recorded payments) or `free_pilot`. Card payments and automatic charging are disabled until a verified merchant provider, signed callbacks, settlement currency and live end-to-end tests are configured.

## Security and operations

- Business-scoped reads and writes; ordinary owners cannot read another business's records, including when identities share an email. The separately protected /admin route allows the bound platform administrator to perform reason-logged support inspection and explicitly confirmed validated corrections.
- Atomic mutations, optimistic revisions, voided audit trails, read-only expiry, duplicate receipt protection.
- Nonce Content Security Policy, HTTPS HSTS, no-store private responses, request size cap, cross-origin POST rejection.
- Public GET `/healthz` checks the D1 schema without returning tenant data. HTTP 503 indicates unhealthy. Managed worker logs contain redacted operational errors.
- Settings → Download JSON backup exports a consistent business snapshot, including voided transactions, receipts and audit history. The export intentionally omits internal account identifiers. Store encrypted copies outside GitHub; CSV exports alone are not backups.
- The automated test suite reconstructs balances from the exported backup and checks permission isolation. See [operations runbook](docs/OPERATIONS.md) for recovery.


### Private administration

The bound platform owner opens `/admin` directly after signing in with the configured owner account. There is no administration link or admin payload in the owner workspace. The trusted managed Sites authentication gateway supplies the stable identity; email is only used for the one-time existing bootstrap. All admin API routes independently enforce the stored administrator identity.

- Businesses and accounts are searchable. Account identity is the stable user ID; multiple businesses under one account and different identities with the same email remain separate.
- Manage trial/active/suspended/terminated/expired status, renewals and manual receipts. Every change needs an explicit confirmation and reason; expired/terminated records retain existing read-only behavior.
- Archive a single business to remove it from all ordinary owner APIs and workspace lists, without deleting or changing its existing records or subscription. Restore it at any time. The 30-day date is a minimum recovery window, **not** an automatic deletion date. No hard delete or identity-provider-account deletion is implemented.
- Support inspection is scoped to one business per request and audited before records are returned. Corrections are limited to the existing validated append-only correction workflow, require explicit confirmation, and record the actual administrator actor. Archived or inactive businesses cannot be corrected.
- Access logs are authenticated application access observations (deduplicated within ten minutes), not provider login or failed-login events. Historical login activity before deployment is unavailable. Existing businesses are included even when they have no new access observation. The UI shows the latest 200 access, audit and manual receipt entries; retained records are not automatically deleted.
- The admin interface is separate from the customer application, not a separate authentication provider. Do not reuse this worker on an untrusted gateway.

### Cloudflare Workers (isolated deployment)

Run `npm test && node scripts/test-cloudflare.mjs` before deploying. Apply migrations to the dedicated D1 database and deploy:

```sh
npx wrangler d1 migrations apply waterop-dms-db --remote
npx wrangler deploy --config wrangler.jsonc
```

Configure Google OAuth web client credentials and an independent session secret in Worker runtime settings, not in GitHub. Use the exact HTTPS callback URL ending in `/oauth/callback`. Enable `MIGRATION_READY=1` only after the isolated database is initialized and Google configuration is verified. This fresh deployment does not copy existing tenant records.
