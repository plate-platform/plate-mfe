# plate-mfe/ — Plate Platform Micro-Frontends

This is the `plate-mfe` submodule of the [plate-platform](../) umbrella. It contains all Vue 3 micro-frontends + the shell host.

> **Read the umbrella [CLAUDE.md](../CLAUDE.md) first** — it documents the full architecture, ports, and federation map. This file covers what's specific to working *inside* `plate-mfe/`.

## MFEs

| Directory | MFE | Port | Role |
|---|---|---|---|
| `shell/` | Shell | 3000 | Host that loads all remotes |
| `origin-mfe/` | Origin | 3001 | Infrastructure UI |
| `workloads-mfe/` | Workloads | 3002 | Onboarding & deployments |
| `assure-mfe/` | Assure | 3003 | Quality assurance UI |
| `flows-mfe/` | Flows | 3004 | Workflow UI |
| `plateai-mfe/` | PlateAI | 3005 | Legacy AI UI |
| `chat-mfe/` | Chat | 3006 | Standalone AI chat (Vercel AI SDK) |
| `agents-factory-mfe/` | Agents Factory | 3007 | Agent demo UI (local-only) |
| `cost-mfe/` | Cost | 3008 | AI cost dashboard (cross-cutting view + admin/unpriced-events) |

## Stack

- Vue 3 (Composition API, `<script setup lang="ts">`) + TypeScript
- Vite 7 + `@originjs/vite-plugin-federation`
- Pinia (state) + Vue Router 4
- Tailwind CSS 3 + Heroicons
- `oidc-client-ts` for OIDC auth
- `@ai-sdk/vue` (chat-mfe) talking to `apis/ai-chat-api/` on :3010

## Dev

```bash
bash scripts/install-all.sh   # install deps for every MFE
bash scripts/dev-all.sh       # start all concurrently (logs in ./logs/)
bash scripts/stop-all.sh
npm run lint                  # per-MFE
```

Or from the umbrella: `make dev-mfes`.

## Module Federation rules

- **Shared deps** (`vue`, `vue-router`, `pinia`) are singletons across all MFEs. Adding a new shared dep means updating every `vite.config.ts`.
- **Runtime config** is read from `window.__PLATE_CONFIG__` (injected via `public/config.js`, a K8s ConfigMap in prod). **Never** read API URLs from `import.meta.env` or hardcode them.
- New MFE? Register in shell's `remotes` map AND the prod nginx config.

## Subagent for code review

For reviews touching code here, prefer the `mfe-reviewer` subagent — it knows Module Federation pitfalls, runtime-config discipline, and shared-singleton requirements.

## Submodule workflow

When committing changes here, use `/submodule-commit plate-mfe "<message>"` from the umbrella.
