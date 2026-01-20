# Plate Platform - Micro Frontend Architecture

## Project Overview
Plate Platform is a comprehensive platform engineering solution built with a micro frontend architecture. Each service area (Infrastructure, Flows, Assure, Workloads) is independently deployable while sharing a common shell application.

## ✅ Project Setup Progress

- [x] Create copilot-instructions.md
- [ ] Scaffold Shell application (host)
- [ ] Scaffold Infrastructure MFE
- [ ] Scaffold Flows MFE
- [ ] Scaffold Assure MFE
- [ ] Scaffold Workloads MFE
- [ ] Create shared scripts
- [ ] Install dependencies
- [ ] Create VS Code tasks
- [ ] Documentation

## Architecture

### Module Federation Structure
- **Shell (Host)**: Port 3000 - Provides layout, auth, routing, navigation
- **Infrastructure MFE**: Port 3001 - Cluster/namespace/AWS resource management
- **Flows MFE**: Port 3002 - CI/CD pipelines and workflows
- **Assure MFE**: Port 3003 - Test automation and quality gates
- **Workloads MFE**: Port 3004 - Application deployments and monitoring

### Tech Stack
- Vue 3.5+ (Composition API, script setup)
- Vite 5.4+ with @originjs/vite-plugin-federation
- Vue Router 4 + Pinia for state
- Tailwind CSS 3+ for styling
- oidc-client-ts for authentication
- Runtime config via config.js for K8s

## Development Guidelines

### Code Standards
- Use Composition API with `<script setup>`
- TypeScript for type safety
- Composables for shared logic
- Props validation and TypeScript interfaces

### Styling
- Tailwind CSS utility classes
- Dark mode support via `dark:` classes
- Consistent spacing and colors
- Responsive design (mobile-first)

### State Management
- Pinia stores for each MFE
- Shared auth state via composables
- Token broadcasting with CustomEvents

### Authentication
- OIDC with Authentik IdP
- PKCE flow for security
- Token storage in localStorage
- Cross-MFE token sync

## File Structure
```
ui-v2/
├── shell/               # Host application
├── infrastructure-mfe/  # Infrastructure management
├── flows-mfe/          # CI/CD pipelines
├── assure-mfe/         # Test automation
├── workloads-mfe/      # Workload management
└── scripts/            # Shared build/dev scripts
```
