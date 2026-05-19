# Authentication & Mode Selection

Plate Platform ships in two modes, controlled by a single runtime config flag.

| Mode | `AUTH_ENABLED` | Requires Authentik? | Use when |
|---|---|---|---|
| **OSS** | `false` | No — sign-in is bypassed; `/login` redirects to `/dashboard`. | Local development of the open-source stack, demos, CI smoke tests, environments without an IdP. |
| **Enterprise** | `true` | Yes — must reach the OIDC discovery doc and validate tokens against JWKS. | Any deployment that needs real user identity, RBAC, audit, or the enterprise-only features (Assure AI, multi-cloud Agents Factory, etc.). |

This split is a deliberate policy: **OSS never depends on an external IdP**, while enterprise requires one. The shell binary is the same in both cases — only the runtime config changes.

## How the flag is consumed

- Frontend ([shell/src/composables/useAuth.js](shell/src/composables/useAuth.js)) — when `AUTH_ENABLED === false`, `useAuth.init()` returns early without instantiating the OIDC client. No discovery fetch, no JWKS validation, no redirect.
- Backend (`apis/*/config.yaml` → `auth.enabled`) — when false, the auth middleware is not installed; all routes are open. Override via the `AUTH_ENABLED` environment variable at process launch.

## Switching modes locally

Two example templates live next to the live config:

```
shell/public/
├── config.js                       ← live, served at /config.js
├── config.oss.example.js           ← OSS template (AUTH_ENABLED: false)
└── config.enterprise.example.js    ← Enterprise template (AUTH_ENABLED: true + MFE remotes)
```

To switch:

```bash
# OSS mode
cp shell/public/config.oss.example.js shell/public/config.js

# Enterprise mode — copy then edit AUTH_AUTHORITY / AUTH_CLIENT_ID to match your Authentik instance
cp shell/public/config.enterprise.example.js shell/public/config.js
```

Vite serves `public/` statically, so a browser refresh picks up the change — no rebuild needed.

In production both modes use the same shell container; a Kubernetes ConfigMap mounted over `/config.js` provides the per-environment values.

## Enterprise: setting up the Authentik OIDC application

The legacy `authentik-bootstrap/` directory referenced in older docs was a local-only, uncommitted helper and is no longer the source of truth. Configure Authentik manually instead — these are the canonical steps. Adjust hostnames to match your environment.

### Prerequisites

- An Authentik instance reachable from the browser (TLS recommended in any non-local environment).
- Admin access to its UI at `https://<authentik-host>/if/admin/`.
- Authentik 2024.x or newer.

### 1. Create the OAuth2 / OpenID Provider

In the admin UI, navigate to **Applications → Providers → Create** and select **OAuth2/OpenID Provider**.

| Field | Value |
|---|---|
| Name | `Plate Platform` |
| Authorization flow | `default-provider-authorization-implicit-consent` (or your tenant's equivalent) |
| Client type | `Public` |
| Client ID | *Leave auto-generated. Copy this value — it becomes `AUTH_CLIENT_ID` in `config.js`.* |
| Redirect URIs | `http://localhost:3000/auth/callback` (add the prod URI as a second line when deploying) |
| Signing Key | `authentik Self-signed Certificate` (or a real cert in production) |
| Subject mode | `Based on the User's hashed ID` |
| Scopes | `openid`, `profile`, `email` (the defaults) |

Save. The provider page will now show its OIDC endpoints; note the **OpenID Configuration URL** — it's the value you'll feed `oidc-client-ts` and should look like:

```
https://<authentik-host>/application/o/<slug>/.well-known/openid-configuration
```

…where `<slug>` is set in the next step.

### 2. Create the Application

Navigate to **Applications → Applications → Create**.

| Field | Value |
|---|---|
| Name | `Plate Platform` |
| Slug | `plate-local` *(this is the URL path component — keep it stable; it appears in `AUTH_AUTHORITY`)* |
| Provider | Select the OAuth2 provider created in step 1 |
| Launch URL | `http://localhost:3000` |
| Open in new tab | Off |

Save.

### 3. Verify

From a shell with network access to Authentik:

```bash
curl -sS -o /dev/null -w "%{http_code}\n" \
  https://<authentik-host>/application/o/plate-local/.well-known/openid-configuration
# Expect: 200
```

If you get **404**, the application slug is wrong or the provider wasn't bound to the application. Double-check both in the admin UI.

### 4. Wire the values into config.js

Edit `shell/public/config.js` (copied from `config.enterprise.example.js`):

```js
AUTH_ENABLED: true,
AUTH_AUTHORITY:                'https://<authentik-host>/application/o/plate-local/',
AUTH_CLIENT_ID:                '<client-id-copied-from-step-1>',
AUTH_REDIRECT_URI:             'http://localhost:3000/auth/callback',
AUTH_POST_LOGOUT_REDIRECT_URI: 'http://localhost:3000/',
AUTH_SCOPE:                    'openid profile email',
AUTH_END_SESSION_ENDPOINT:     'https://<authentik-host>/application/o/plate-local/end-session/',
```

Refresh `http://localhost:3000` — you should see the login screen, and clicking **Sign in with SSO** should redirect to Authentik and back.

### 5. Backend services

Each Go service has its own `auth` block in `apis/<service>/config.yaml` that mirrors the same JWKS / issuer / audience values. In enterprise deployments these come from the same ConfigMap; locally, either edit the YAML or pass overrides:

```bash
AUTH_JWKS_URL='https://<authentik-host>/application/o/plate-local/jwks/' \
AUTH_ISSUER='https://<authentik-host>/application/o/plate-local/' \
AUTH_AUDIENCE='<client-id>' \
./assure serve
```

## Troubleshooting

| Symptom | Most likely cause |
|---|---|
| `/login` shows "Failed to fetch" | `AUTH_AUTHORITY` points at an Authentik path that returns 404 on `.well-known/openid-configuration`. The application slug doesn't exist or the provider isn't bound. |
| Backend panics on startup: *"failed to initialize JWKS"* | Same root cause as above — the BE auth middleware can't load JWKS. For local OSS-mode work, set `AUTH_ENABLED=false` in the process env to bypass; for enterprise, fix the Authentik app. |
| Sign-in redirects to Authentik but then fails with *"redirect_uri mismatch"* | The redirect URI on the Authentik provider doesn't include the exact value the browser sends. Add `http://localhost:3000/auth/callback` to the provider's Redirect URIs list. |
| Token validates but user gets 403 from APIs | The audience claim doesn't match. Confirm `AUTH_AUDIENCE` on each Go service equals the OAuth Client ID. |
