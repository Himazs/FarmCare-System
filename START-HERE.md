# FarmCare Poultry Pharmacy — source and operating pack

Prepared: 24 October 2026, Sri Lanka time
Release: 2026-10-24-r1
Live application: https://farmcare-system.hello-farmcare.workers.dev/

This ZIP is a source-code and documentation handover of the current Cloudflare
pilot. It is not a promise that the remaining production features are complete.

## Open these first

1. **User-Manual.html** — illustrated-by-layout, searchable, offline user guide.
   Open in a web browser. Use the browser's Print command to print or save a PDF.
2. **Docs/USER-MANUAL.md** — the same operating instructions as plain text.
3. **Docs/DEPLOYMENT-GUIDE.md** — rebuild, local database setup and deployment.
4. **Docs/TECHNICAL-HANDOVER.md** — architecture, endpoints and source map.
5. **Docs/KNOWN-LIMITATIONS.md** — actual limitations of this release.
6. **Docs/BACKUP-AND-RECOVERY.md** — business backups and recovery boundaries.
7. **Docs/SECURITY-AND-ACCOUNTS.md** — roles, sessions and safe account setup.
8. **Docs/DATABASE-DICTIONARY.md** — every table, column and foreign key.

## Folders

| Folder | Contents |
| --- | --- |
| Source | Complete tracked application source, pinned dependencies and tests; original Sites entry point plus standalone Cloudflare adapter |
| Deployment | Exact prebuilt self-contained Cloudflare Worker and its deployment configuration |
| Database | Repeatable empty schema SQL, with no staff credentials or business records |
| Docs | User and developer documentation |
| Tools | Offline account-setup generator; prompts for passwords instead of embedding them |
| MANIFEST.json | File sizes and SHA-256 hashes to verify the package |

## What this archive excludes

No real passwords, account password hashes, session tokens, Cloudflare API keys,
Git credentials, node_modules, local runtime databases, logs or live business
records are included. Dependencies can be reinstalled from pnpm-lock.yaml.
The account IDs/database IDs in configuration identify the shop's deployment;
they are not authentication tokens. Edit them when deploying to another account.

The original uploaded logo could not be retrieved for this handover. The current
standalone UI displays an FC placeholder; the legacy Sites source retains its
earlier icon. The logo file is not included.

The running application and user database remain where they are. Creating this
archive does not replace the application, reset credentials or export sales.
Download live business records separately from Settings → Download backup.

## Current verification

The implementation passed 23 automated tests and TypeScript checking. After a
small equivalent hash-formatting cleanup, the 14 authentication/standalone tests
were rerun and passed. The deployed login screen was verified in the browser;
the owner subsequently reported successful login and working functions. This
does not replace a full shop acceptance test or a tested restore procedure.

No paid plan, domain or SMS subscription is included in this handover.
