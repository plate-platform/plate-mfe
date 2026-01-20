# Plate Platform UI v2

A modern micro frontend architecture for platform engineering, built with Vue 3, Vite, and Module Federation.

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ and npm 9+
- Basic understanding of Vue 3 Composition API

### Install Dependencies

```bash
cd shell
npm install
```

### Run Development Server

```bash
# Option 1: Run shell only
cd shell
npm run dev

# Option 2: Run all services (when MFEs are created)
cd ui-v2
./scripts/dev-all.sh
```

The shell application will be available at [http://localhost:3000](http://localhost:3000)

### Stop All Services

```bash
./scripts/stop-all.sh
```

## 📁 Project Structure

```
ui-v2/
├── shell/                          # Host application (Port 3000)
│   ├── src/
│   │   ├── composables/           # Shared composables
│   │   │   ├── useAuth.js         # OIDC authentication
│   │   │   └── useDarkMode.js     # Dark mode toggle
│   │   ├── layouts/
│   │   │   └── MainLayout.vue     # Main layout with sidebar
│   │   ├── views/
│   │   │   ├── DashboardView.vue  # Landing page
│   │   │   ├── AuthCallbackView.vue
│   │   │   └── MicroFrontendView.vue
│   │   ├── router/
│   │   │   └── index.js           # Vue Router config
│   │   ├── App.vue                # Root component
│   │   ├── main.js                # Entry point
│   │   └── style.css              # Tailwind styles
│   ├── public/
│   │   └── config.js              # Runtime configuration
│   ├── vite.config.ts             # Vite + Module Federation
│   ├── tailwind.config.js         # Tailwind configuration
│   └── package.json
│
├── scripts/                        # Development scripts
│   ├── dev-all.sh                 # Start all services
│   ├── build-all.sh               # Build all services
│   └── stop-all.sh                # Stop all services
│
└── logs/                          # Service logs (created at runtime)
```

## 🔧 Configuration

### Runtime Configuration

The application uses `public/config.js` for runtime configuration, making it Kubernetes-ready:

```javascript
window.__PLATE_CONFIG__ = {
  APP_TITLE: 'Plate Platform',
  AUTH_ENABLED: true,
  AUTH_AUTHORITY: 'http://localhost:9000/application/o/plate/',
  // ... other configs
}
```

This file can be mounted as a ConfigMap in Kubernetes without rebuilding the application.

### Module Federation

Micro frontends are loaded dynamically via Module Federation. Configure remote URLs in `vite.config.ts`:

```javascript
remotes: {
  infrastructureMfe: 'http://localhost:3001/assets/remoteEntry.js',
  flowsMfe: 'http://localhost:3002/assets/remoteEntry.js',
  // ...
}
```

## 🎨 Features

- ✅ **Micro Frontend Architecture** - Independently deployable modules
- ✅ **Vue 3 Composition API** - Modern reactive framework
- ✅ **Tailwind CSS** - Utility-first styling with dark mode
- ✅ **OIDC Authentication** - Secure authentication with token broadcasting
- ✅ **Module Federation** - Dynamic micro frontend loading
- ✅ **Runtime Configuration** - Kubernetes-ready configuration
- ✅ **Dark Mode** - Toggle with localStorage persistence

## 🔐 Authentication

The application uses OIDC (OpenID Connect) for authentication:

1. User clicks "Sign In" → redirects to AUTH_AUTHORITY
2. After authentication → redirects to `/auth/callback`
3. AuthCallbackView handles the callback and stores the token
4. Token is broadcast to all MFEs via:
   - `window.__PLATE_AUTH_TOKEN__`
   - CustomEvent: `plate:auth:token-changed`
   - localStorage: `plate_auth_token`

## 🏗️ Creating Micro Frontends

To create a new micro frontend (e.g., infrastructure-mfe):

```bash
# Create the MFE
npx create-vite@latest infrastructure-mfe -- --template vue
cd infrastructure-mfe

# Install dependencies
npm install vue-router pinia @heroicons/vue tailwindcss@3 @originjs/vite-plugin-federation

# Configure vite.config.js for Module Federation
# See arch.md for detailed configuration
```

## 📦 Building for Production

```bash
# Build all services
./scripts/build-all.sh

# Or build individually
cd shell
npm run build
```

Build outputs are in each service's `dist/` directory.

## 🐛 Troubleshooting

### Port already in use

```bash
./scripts/stop-all.sh
# Or manually:
lsof -ti:3000 | xargs kill -9
```

### Module Federation errors

1. Ensure all MFEs are running before accessing the shell
2. Check console for remote loading errors
3. Verify remote URLs in `vite.config.ts`

### Dark mode not persisting

Check localStorage key: `plate_theme` (should be "light" or "dark")

## 📚 Documentation

- [arch.md](arch.md) - Detailed architecture documentation
- [Vue 3 Docs](https://vuejs.org/)
- [Vite Module Federation](https://github.com/originjs/vite-plugin-federation)
- [Tailwind CSS](https://tailwindcss.com/)

## 🎯 Next Steps

1. ✅ Shell application complete
2. ⏳ Create Infrastructure MFE
3. ⏳ Create Flows MFE
4. ⏳ Create Assure MFE
5. ⏳ Create Workloads MFE
6. ⏳ Test Module Federation integration
7. ⏳ Add E2E tests
8. ⏳ Deploy to Kubernetes

## 📝 License

MIT

---

**Built with ❤️ for Platform Engineering**
