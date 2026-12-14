// DEPRECATED: Strive DB migrated from Aiven MySQL/Hyperdrive to Cloudflare D1.
// The Aiven service behind the old Hyperdrive config no longer exists (its
// hostname returns NXDOMAIN), which made every DB endpoint return HTTP 500.
//
// Apply the D1 schema instead:
//   npx wrangler d1 execute strive-db --remote --file=./schema.sql
//
// This stub is kept only so old command lines fail loudly with guidance.
throw new Error(
  'push_schema.mjs is deprecated: use schema.sql with wrangler d1 execute (see schema.sql header).',
);
