# Cloud-Native Configuration Pattern

## Overview

All Plate micro frontends use a **runtime configuration pattern** that makes them fully cloud-native and Kubernetes-ready. This approach allows configuration changes without rebuilding or redeploying the application.

## How It Works

### 1. Configuration File Structure

Each MFE includes a `public/config.js` file that defines configuration as a global variable:

```javascript
// public/config.js
window.__PLATE_CONFIG__ = {
  // Application
  APP_TITLE: 'Plate Platform',
  
  // Authentication
  AUTH_ENABLED: true,
  AUTH_AUTHORITY: 'http://localhost:9000/application/o/plate/',
  AUTH_CLIENT_ID: 'plate-web',
  AUTH_REDIRECT_URI: 'http://localhost:3000/auth/callback',
  AUTH_POST_LOGOUT_REDIRECT_URI: 'http://localhost:3000',
  AUTH_SCOPE: 'openid profile email',
  
  // API Endpoints
  INFRASTRUCTURE_API_URL: 'http://localhost:8080/api/v1',
  FLOWS_API_URL: 'http://localhost:8086/api/v1',
  ASSURE_API_URL: 'http://localhost:8087/api/v1',
  WORKLOADS_API_URL: 'http://localhost:8088/api/v1',
  
  // Micro Frontend URLs (for Module Federation)
  INFRASTRUCTURE_MFE_URL: 'http://localhost:3001',
  FLOWS_MFE_URL: 'http://localhost:3002',
  ASSURE_MFE_URL: 'http://localhost:3003',
  WORKLOADS_MFE_URL: 'http://localhost:3004',
  
  // Features
  ENABLE_DARK_MODE: true,
}
```

### 2. Load Configuration Before App

In `index.html`, load config.js **before** the application bundle:

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Plate Platform</title>
    <!-- Load config FIRST -->
    <script src="/config.js"></script>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.js"></script>
  </body>
</html>
```

### 3. Access Configuration in Code

Access configuration anywhere in your application:

```javascript
// In composables, components, or services
const config = window.__PLATE_CONFIG__ || {}

// Use configuration values
const authEnabled = config.AUTH_ENABLED !== false
const apiUrl = config.INFRASTRUCTURE_API_URL
```

## Kubernetes Deployment

### ConfigMap

Create a ConfigMap containing the configuration file:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: plate-shell-config
  namespace: plate-system
data:
  config.js: |
    window.__PLATE_CONFIG__ = {
      APP_TITLE: 'Plate Platform',
      AUTH_ENABLED: true,
      AUTH_AUTHORITY: 'https://auth.company.com/application/o/plate/',
      AUTH_CLIENT_ID: 'plate-production',
      AUTH_REDIRECT_URI: 'https://plate.company.com/auth/callback',
      AUTH_POST_LOGOUT_REDIRECT_URI: 'https://plate.company.com',
      AUTH_SCOPE: 'openid profile email',
      INFRASTRUCTURE_API_URL: 'https://api.company.com/infrastructure/v1',
      FLOWS_API_URL: 'https://api.company.com/flows/v1',
      ASSURE_API_URL: 'https://api.company.com/assure/v1',
      WORKLOADS_API_URL: 'https://api.company.com/workloads/v1',
      INFRASTRUCTURE_MFE_URL: 'https://mfe.company.com/infrastructure',
      FLOWS_MFE_URL: 'https://mfe.company.com/flows',
      ASSURE_MFE_URL: 'https://mfe.company.com/assure',
      WORKLOADS_MFE_URL: 'https://mfe.company.com/workloads',
      ENABLE_DARK_MODE: true,
    }
```

### Mount ConfigMap as Volume

Mount the ConfigMap to replace the default config.js file:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: plate-shell
  namespace: plate-system
spec:
  template:
    spec:
      containers:
      - name: shell
        image: plate-shell:latest
        ports:
        - containerPort: 80
        volumeMounts:
        - name: config
          mountPath: /usr/share/nginx/html/config.js
          subPath: config.js
      volumes:
      - name: config
        configMap:
          name: plate-shell-config
```

### Nginx Configuration

For production deployments with Nginx:

```nginx
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    # Serve config.js with no caching
    location = /config.js {
        expires -1;
        add_header Cache-Control "no-store, no-cache, must-revalidate";
    }

    # Serve static assets with caching
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # SPA fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

## Helm Chart Integration

### values.yaml

```yaml
config:
  appTitle: "Plate Platform"
  authEnabled: true
  authAuthority: "https://auth.company.com/application/o/plate/"
  authClientId: "plate-production"
  authRedirectUri: "https://plate.company.com/auth/callback"
  authPostLogoutRedirectUri: "https://plate.company.com"
  authScope: "openid profile email"
  infrastructureApiUrl: "https://api.company.com/infrastructure/v1"
  flowsApiUrl: "https://api.company.com/flows/v1"
  assureApiUrl: "https://api.company.com/assure/v1"
  workloadsApiUrl: "https://api.company.com/workloads/v1"
  infrastructureMfeUrl: "https://mfe.company.com/infrastructure"
  flowsMfeUrl: "https://mfe.company.com/flows"
  assureMfeUrl: "https://mfe.company.com/assure"
  workloadsMfeUrl: "https://mfe.company.com/workloads"
  enableDarkMode: true
```

### ConfigMap Template

```yaml
# templates/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "plate-shell.fullname" . }}-config
  labels:
    {{- include "plate-shell.labels" . | nindent 4 }}
data:
  config.js: |
    window.__PLATE_CONFIG__ = {
      APP_TITLE: {{ .Values.config.appTitle | quote }},
      AUTH_ENABLED: {{ .Values.config.authEnabled }},
      AUTH_AUTHORITY: {{ .Values.config.authAuthority | quote }},
      AUTH_CLIENT_ID: {{ .Values.config.authClientId | quote }},
      AUTH_REDIRECT_URI: {{ .Values.config.authRedirectUri | quote }},
      AUTH_POST_LOGOUT_REDIRECT_URI: {{ .Values.config.authPostLogoutRedirectUri | quote }},
      AUTH_SCOPE: {{ .Values.config.authScope | quote }},
      INFRASTRUCTURE_API_URL: {{ .Values.config.infrastructureApiUrl | quote }},
      FLOWS_API_URL: {{ .Values.config.flowsApiUrl | quote }},
      ASSURE_API_URL: {{ .Values.config.assureApiUrl | quote }},
      WORKLOADS_API_URL: {{ .Values.config.workloadsApiUrl | quote }},
      INFRASTRUCTURE_MFE_URL: {{ .Values.config.infrastructureMfeUrl | quote }},
      FLOWS_MFE_URL: {{ .Values.config.flowsMfeUrl | quote }},
      ASSURE_MFE_URL: {{ .Values.config.assureMfeUrl | quote }},
      WORKLOADS_MFE_URL: {{ .Values.config.workloadsMfeUrl | quote }},
      ENABLE_DARK_MODE: {{ .Values.config.enableDarkMode }},
    }
```

## Environment-Specific Configurations

### Development
```javascript
// public/config-dev.js
window.__PLATE_CONFIG__ = {
  AUTH_AUTHORITY: 'http://localhost:9000/application/o/plate/',
  INFRASTRUCTURE_API_URL: 'http://localhost:8080/api/v1',
  // ... local endpoints
}
```

### Staging
```javascript
// public/config-staging.js
window.__PLATE_CONFIG__ = {
  AUTH_AUTHORITY: 'https://auth-staging.company.com/application/o/plate/',
  INFRASTRUCTURE_API_URL: 'https://api-staging.company.com/infrastructure/v1',
  // ... staging endpoints
}
```

### Production
```javascript
// public/config-production.js
window.__PLATE_CONFIG__ = {
  AUTH_AUTHORITY: 'https://auth.company.com/application/o/plate/',
  INFRASTRUCTURE_API_URL: 'https://api.company.com/infrastructure/v1',
  // ... production endpoints
}
```

## Benefits

✅ **Zero Rebuild Required** - Change configuration without rebuilding the app  
✅ **Environment Agnostic** - Same Docker image works in all environments  
✅ **Kubernetes Native** - Leverage ConfigMaps for configuration management  
✅ **Easy Updates** - Update configuration with `kubectl edit configmap`  
✅ **GitOps Ready** - Configuration stored in version control  
✅ **Security** - No secrets baked into the image  
✅ **Fast Rollbacks** - Revert configuration instantly  

## Best Practices

1. **Never hardcode** API URLs or authentication settings in the code
2. **Always** load config.js before the app bundle
3. **Use ConfigMaps** for Kubernetes deployments
4. **Disable caching** for config.js to ensure latest version is always loaded
5. **Validate configuration** on app startup with error messages
6. **Document** all configuration options in README
7. **Version control** environment-specific configs separately

## Template for New MFEs

When creating a new micro frontend, use this template:

```javascript
// public/config.js - Template for new MFE
window.__PLATE_CONFIG__ = {
  // Application
  APP_TITLE: 'Service Name',
  
  // Authentication (shared across all MFEs)
  AUTH_ENABLED: true,
  AUTH_AUTHORITY: 'http://localhost:9000/application/o/plate/',
  AUTH_CLIENT_ID: 'plate-web',
  AUTH_REDIRECT_URI: 'http://localhost:3000/auth/callback',
  AUTH_POST_LOGOUT_REDIRECT_URI: 'http://localhost:3000',
  AUTH_SCOPE: 'openid profile email',
  
  // Service-specific API endpoints
  SERVICE_API_URL: 'http://localhost:8080/api/v1',
  
  // Feature flags
  ENABLE_DARK_MODE: true,
  ENABLE_FEATURE_X: false,
}
```

## Troubleshooting

### Config not loaded
- Verify config.js is in `public/` directory
- Check `<script src="/config.js"></script>` is in index.html **before** main.js
- Clear browser cache

### Wrong environment config in Kubernetes
- Check ConfigMap: `kubectl get configmap plate-shell-config -o yaml`
- Verify volume mount in deployment
- Restart pods: `kubectl rollout restart deployment/plate-shell`

### CORS errors with API
- Verify API_URL in config matches actual API endpoint
- Check API CORS settings allow frontend origin
- Inspect network tab for actual request URLs

---

**This pattern ensures all Plate micro frontends are truly cloud-native and production-ready!**
