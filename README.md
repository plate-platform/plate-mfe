# Plate Platform - Micro Frontend Architecture

A modern, scalable micro frontend architecture for platform engineering, built with Vue 3, Vite, and Module Federation.

## 🚀 Quick Start

### 1. Clone with Submodules

```bash
git clone --recursive git@github.com:plate-platform/plate-mfe.git
cd plate-mfe
```

If you already cloned without `--recursive`:
```bash
git submodule update --init --recursive
```

### 2. Install Dependencies

```bash
# Install for all MFEs
bash scripts/install-all.sh

# Or manually for each:
cd shell && npm install
cd ../origin-mfe && npm install
cd ../workloads-mfe && npm install
cd ../assure-mfe && npm install
cd ../flows-mfe && npm install
cd ../plateai-mfe && npm install
```

### 3. Start All Services

```bash
# From the plate-mfe directory
bash scripts/dev-all.sh
```

This starts all 6 microfrontends:
- **Shell** (Host): http://localhost:3000
- **Origin MFE**: http://localhost:3001
- **Workloads MFE**: http://localhost:3002
- **Assure MFE**: http://localhost:3003
- **Flows MFE**: http://localhost:3004
- **PlateAI MFE**: http://localhost:3005

Logs are saved in `./logs/`

### 4. Stop All Services

```bash
bash scripts/stop-all.sh
```

## 🏗️ Architecture Overview

```
plate-platform-ui/
├── shell/                    # Host application (Port 3000)
│   ├── src/
│   │   ├── composables/     # Shared composables (auth, dark mode)
│   │   ├── layouts/         # MainLayout with sidebar + header
│   │   ├── views/           # Dashboard, AuthCallback, MFE loader
│   │   ├── router/          # Vue Router configuration
│   │   └── main.js          # App entry point
│   ├── public/config.js     # Runtime configuration (K8s ready)
│   └── vite.config.js       # Module Federation host config
│
├── infrastructure-mfe/       # Infrastructure Management (Port 3001)
│   └── Clusters, Namespaces, AWS Resources
│
├── flows-mfe/               # CI/CD Pipelines (Port 3002)
│   └── Pipelines, Workflows, Deployments
│
├── assure-mfe/              # Test Automation (Port 3003)
│   └── Test Suites, Quality Gates, Results
│
├── workloads-mfe/           # Workload Management (Port 3004)
│   └── Deployments, Services, Monitoring
│
└── scripts/                 # Development & build scripts
    ├── dev-all.sh          # Start all services
    ├── build-all.sh        # Build all MFEs
    └── stop-all.sh         # Stop all services
```

## 🚀 Tech Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| Vue 3 | 3.5+ | UI Framework with Composition API |
| Vite | 5.4+ | Build tool with Module Federation |
| Vue Router | 4.x | Client-side routing |
| Pinia | Latest | State management |
| Tailwind CSS | 3.x | Utility-first styling |
| Heroicons | Latest | Icon library |
| oidc-client-ts | Latest | OIDC authentication |
| @originjs/vite-plugin-federation | Latest | Module Federation for Vite |

## 📋 Prerequisites

- Node.js 18+ and npm 9+
- Basic understanding of Vue 3 Composition API
- Familiarity with micro frontend concepts

## 🎯 Quick Start

### 1. Create Shell Application

```bash
# Create project directory
mkdir plate-platform-ui && cd plate-platform-ui

# Create Shell with Vite + Vue template
npx create-vite@latest shell -- --template vue

# Install dependencies
cd shell
npm install vue-router pinia @heroicons/vue tailwindcss@3 postcss autoprefixer @originjs/vite-plugin-federation oidc-client-ts @vitejs/plugin-vue
```

### 2. Configure Tailwind CSS

**tailwind.config.js:**
```js
export default {
  content: ['./index.html', './src/**/*.{vue,js,ts,jsx,tsx}'],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#f0f9ff',
          100: '#e0f2fe',
          200: '#bae6fd',
          300: '#7dd3fc',
          400: '#38bdf8',
          500: '#0ea5e9',
          600: '#0284c7',
          700: '#0369a1',
          800: '#075985',
          900: '#0c4a6e',
        }
      }
    }
  }
}
```

**postcss.config.js:**
```js
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
}
```

**src/style.css:**
```css
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer components {
  .page-container {
    @apply max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6;
  }
  
  .card {
    @apply bg-white dark:bg-gray-900 rounded-lg shadow border border-gray-200 dark:border-gray-800 p-6;
  }
  
  .btn {
    @apply px-4 py-2 rounded-lg font-medium transition-colors focus:outline-none focus:ring-2;
  }
  
  .btn-primary {
    @apply bg-primary-600 text-white hover:bg-primary-700;
  }
}
```

### 3. Configure Module Federation

**vite.config.js:**
```js
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import federation from '@originjs/vite-plugin-federation'

export default defineConfig({
  plugins: [
    vue(),
    federation({
      name: 'shell',
      remotes: {
        infrastructureMfe: 'http://localhost:3001/assets/remoteEntry.js',
        flowsMfe: 'http://localhost:3002/assets/remoteEntry.js',
        assureMfe: 'http://localhost:3003/assets/remoteEntry.js',
        workloadsMfe: 'http://localhost:3004/assets/remoteEntry.js',
      },
      shared: ['vue', 'vue-router', 'pinia']
    })
  ],
  resolve: {
    alias: { '@': '/src' }
  },
  server: { port: 3000 },
  preview: { port: 3000 },
  build: { target: 'esnext' }
})
```

### 4. Runtime Configuration

**public/config.js:**
```js
window.__PLATE_CONFIG__ = {
  APP_TITLE: 'Plate Platform',
  
  // Authentication
  AUTH_ENABLED: true,
  AUTH_AUTHORITY: 'http://localhost:9000/application/o/plate/',
  AUTH_CLIENT_ID: 'plate-web',
  AUTH_REDIRECT_URI: 'http://localhost:3000/auth/callback',
  
  // API Endpoints
  INFRASTRUCTURE_API_URL: 'http://localhost:8080/api/v1',
  FLOWS_API_URL: 'http://localhost:8086/api/v1',
  ASSURE_API_URL: 'http://localhost:8087/api/v1',
  WORKLOADS_API_URL: 'http://localhost:8088/api/v1',
  
  // Features
  ENABLE_DARK_MODE: true,
}
```

## 📁 Key Files to Create

### Shell Application

1. **src/composables/useAuth.js** - OIDC authentication with token broadcasting
2. **src/composables/useDarkMode.js** - Dark mode toggle with localStorage
3. **src/layouts/MainLayout.vue** - Sidebar + Header + Content layout
4. **src/views/DashboardView.vue** - Landing page with service cards
5. **src/views/AuthCallbackView.vue** - OIDC callback handler
6. **src/views/MicroFrontendView.vue** - Generic MFE loader
7. **src/router/index.js** - Routes for dashboard + 4 MFE routes
8. **src/main.js** - App initialization
9. **src/App.vue** - Root component (simple router-view)

## 🎨 UI Design Guidelines

### Layout Structure
```
┌─────────────────────────────────────────┐
│ Logo + Title      | Page Title | Theme  │ ← Header (64px)
├──────────┬──────────────────────────────┤
│          │                              │
│ Dashboard│                              │
│ Infra    │      Main Content Area       │
│ Flows    │      (router-view)           │
│ Assure   │                              │
│ Workloads│                              │
│          │                              │
│          │                              │
└──────────┴──────────────────────────────┘
↑ Sidebar (256px)
```

### Color Scheme
- **Primary**: Blue (#0ea5e9) - Infrastructure
- **Purple**: (#a855f7) - Flows  
- **Green**: (#10b981) - Assure
- **Orange**: (#f59e0b) - Workloads
- **Dark Mode**: Gray 900-950 backgrounds

### Components
- **Cards**: White/Gray-900 background, rounded-lg, shadow, border
- **Buttons**: Primary (blue), Secondary (gray)
- **Icons**: Heroicons outline style, 5x5 (w-5 h-5)
- **Navigation**: Active state with primary-50/900 background

## 🔐 Authentication Flow

> For the OSS vs Enterprise mode split, runtime-config templates, and Authentik setup walkthrough, see [AUTHENTICATION.md](AUTHENTICATION.md). The flow below describes the enterprise (`AUTH_ENABLED: true`) path.

```
1. User clicks "Sign In" → login() called
2. Redirect to AUTH_AUTHORITY for OIDC login
3. User authenticates → Redirect to /auth/callback
4. AuthCallbackView handles callback → Store token
5. Broadcast token via window.__PLATE_AUTH_TOKEN__
6. Dispatch CustomEvent 'plate:auth:token-changed'
7. Redirect to /dashboard
```

## 🧩 Creating Micro Frontends

### Infrastructure MFE Example

```bash
# Create MFE
npx create-vite@latest infrastructure-mfe -- --template vue
cd infrastructure-mfe

# Install dependencies
npm install vue-router pinia @heroicons/vue tailwindcss@3 @originjs/vite-plugin-federation
```

**vite.config.js:**
```js
export default defineConfig({
  plugins: [
    vue(),
    federation({
      name: 'infrastructureMfe',
      filename: 'remoteEntry.js',
      exposes: {
        './App': './src/App.vue',
        './Router': './src/router/index.js'
      },
      shared: ['vue', 'vue-router', 'pinia']
    })
  ],
  server: { port: 3001 },
  preview: { port: 3001 },
  build: { target: 'esnext' }
})
```

## 🛠️ Development Scripts

### dev-all.sh
```bash
#!/bin/bash
echo "🚀 Starting all Plate Platform services..."

# Start all services in background
cd shell && npm run dev > ../logs/shell.log 2>&1 & P1=$!
cd ../infrastructure-mfe && npm run dev > ../logs/infra.log 2>&1 & P2=$!
cd ../flows-mfe && npm run dev > ../logs/flows.log 2>&1 & P3=$!
cd ../assure-mfe && npm run dev > ../logs/assure.log 2>&1 & P4=$!
cd ../workloads-mfe && npm run dev > ../logs/workloads.log 2>&1 & P5=$!

echo "✅ All services started!"
echo "   Shell:          http://localhost:3000"
echo "   Infrastructure: http://localhost:3001"
echo "   Flows:          http://localhost:3002"
echo "   Assure:         http://localhost:3003"
echo "   Workloads:      http://localhost:3004"

wait $P1 $P2 $P3 $P4 $P5
```

### stop-all.sh
```bash
#!/bin/bash
echo "🛑 Stopping all services..."
lsof -ti:3000,3001,3002,3003,3004 | xargs kill -9 2>/dev/null
echo "✅ All services stopped"
```

## 📦 Build & Deploy

### Build all MFEs
```bash
# Build each MFE
cd infrastructure-mfe && npm run build
cd ../flows-mfe && npm run build
cd ../assure-mfe && npm run build
cd ../workloads-mfe && npm run build
cd ../shell && npm run build
```

### Kubernetes Deployment
Each MFE gets its own:
- **Deployment**: With environment-specific replicas
- **Service**: ClusterIP for internal communication
- **ConfigMap**: For public/config.js injection
- **Ingress**: For external routing

## 🔧 Configuration for Kubernetes

**ConfigMap Example:**
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: plate-shell-config
data:
  config.js: |
    window.__PLATE_CONFIG__ = {
      APP_TITLE: 'Plate Platform',
      AUTH_ENABLED: true,
      AUTH_AUTHORITY: 'https://auth.example.com/application/o/plate/',
      INFRASTRUCTURE_API_URL: 'https://api.example.com/infrastructure/v1',
      # ... other configs
    }
```

Mount as volume in deployment:
```yaml
volumeMounts:
  - name: config
    mountPath: /usr/share/nginx/html/config.js
    subPath: config.js
volumes:
  - name: config
    configMap:
      name: plate-shell-config
```

## 🐛 Troubleshooting

### Port already in use
```bash
lsof -ti:3000 | xargs kill -9
```

### Module Federation errors
1. Ensure all MFEs are running before accessing Shell
2. Check console for remote loading errors
3. Verify `remotes` URLs in vite.config.js

### Tailwind not working
1. Ensure `tailwindcss@3` (not v4)
2. Use ES module syntax in postcss.config.js
3. Import style.css in main.js

### Dark mode not persisting
Check localStorage key: `plate_theme`

## 📚 Resources

- [Vue 3 Docs](https://vuejs.org/)
- [Vite Module Federation](https://github.com/originjs/vite-plugin-federation)
- [Tailwind CSS](https://tailwindcss.com/)
- [Heroicons](https://heroicons.com/)
- [oidc-client-ts](https://github.com/authts/oidc-client-ts)

## 🎯 Next Steps

1. ✅ Complete Shell application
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
