# Flows Views Architecture

## Overview

Flows provides three main ways to deploy applications on Kubernetes:

## 1. Source Build 🏗️

**Import source code and build with Cloud Native Buildpacks**

- Users provide Git repository URL (public or private)
- kpack automatically detects language/framework
- Builds container image using Paketo Buildpacks
- Pushes to configured registry (Docker Hub, Harbor, etc.)
- Deploys using `plate-app` Helm chart

### Supported Languages/Frameworks
- Java (Maven, Gradle, Spring Boot)
- Node.js (npm, yarn)
- Go
- Python
- .NET
- Ruby
- PHP

### User Flow
1. Enter Git repository URL
2. Select branch/revision
3. Configure build settings (environment variables, build args)
4. Configure deployment (replicas, resources, ingress)
5. Click "Build & Deploy"
6. Monitor build progress in real-time
7. View deployment status and access application

### Backend Implementation
- Create kpack `Image` resource with:
  - Git source configuration
  - ClusterBuilder reference (e.g., `java-builder`)
  - Registry credentials
  - Cache configuration
- Monitor Image status
- On build success, deploy with Helm:
  ```bash
  helm install <app-name> plate-app-charts/plate-app \
    --set image.repository=<registry>/<image> \
    --set image.tag=<build-tag> \
    --set ingress.enabled=true \
    --set ingress.hosts[0].host=<hostname>
  ```

---

## 2. Image Deploy 🐳

**Import existing container image and deploy directly**

- Users provide container image reference
- Skip build step entirely
- Deploy using `plate-app` Helm chart
- Suitable for pre-built images or images from other CI/CD pipelines

### User Flow
1. Enter container image (e.g., `nginx:latest`, `doeling/my-app:v1.0`)
2. Configure registry credentials (if private)
3. Configure deployment (replicas, resources, ingress, env vars)
4. Click "Deploy"
5. View deployment status and access application

### Backend Implementation
- Validate image exists and is pullable
- Create ImagePullSecret if private registry
- Deploy with Helm:
  ```bash
  helm install <app-name> plate-app-charts/plate-app \
    --set image.repository=<image-repo> \
    --set image.tag=<image-tag> \
    --set imagePullSecrets[0].name=<secret-name> \
    --set ingress.enabled=true \
    --set ingress.hosts[0].host=<hostname>
  ```

---

## 3. App Templates 📋

**Select templates and generate boilerplate projects** *(Coming Soon)*

- Pre-configured project templates for common frameworks
- Generate code with best practices
- Optional: Push to user's Git repository
- Automatically trigger Source Build flow

### Available Templates

#### Go Templates
- **Go Web API** - HTTP server with Gin/Echo framework
- **Go gRPC Service** - gRPC server with protocol buffers
- **Go CLI Tool** - Command-line application with Cobra
- **Go Microservice** - Complete microservice with health checks, metrics

#### Java Templates
- **Spring Boot REST API** - RESTful API with Spring Boot
- **Spring Boot Microservice** - Full microservice with Actuator, Eureka
- **Java Batch Application** - Spring Batch for data processing
- **Quarkus Native** - Quarkus with native compilation

#### Node.js Templates (Future)
- **Express REST API**
- **NestJS Application**
- **Next.js Web App**

#### Python Templates (Future)
- **FastAPI Service**
- **Flask Application**
- **Django Project**

### User Flow
1. Browse template catalog
2. Select template (e.g., "Spring Boot REST API")
3. Configure project:
   - Project name
   - Package/namespace
   - Port number
   - Dependencies
4. Preview generated structure
5. Choose action:
   - **Download ZIP** - Download code locally
   - **Push to Git** - Create repo and push code
   - **Build & Deploy** - Push to Git → Build → Deploy (full flow)

### Backend Implementation
- Template engine generates project structure:
  ```
  shipping-service/
    pom.xml (or go.mod)
    src/
      main/
        java/com/example/App.java
        resources/
          application.properties
    README.md
    .mvn/wrapper/  (for Java)
  ```
- If "Push to Git" selected:
  - Create GitHub repo via API
  - Initialize Git
  - Commit and push generated code
- If "Build & Deploy" selected:
  - Execute "Push to Git" flow
  - Automatically create kpack Image resource
  - Redirect to Source Build view with build monitoring

---

## Helm Chart Integration

All three flows use the **plate-app** Helm chart for deployment:

### Chart Repository
- **GitHub**: `plate-platform/plate-app-charts`
- **Location**: `bootstrap-plate/plate-app-charts/`

### Chart Features
- ✅ Deployment with configurable replicas
- ✅ Service (ClusterIP, NodePort, LoadBalancer)
- ✅ Ingress with TLS (cert-manager integration)
- ✅ ConfigMaps and Secrets
- ✅ Resource limits/requests
- ✅ Liveness/Readiness probes
- ✅ Horizontal Pod Autoscaling (HPA)
- ✅ Environment variables
- ✅ Node selectors, tolerations, affinity

### Example Helm Install
```bash
helm install my-app plate-app-charts/plate-app \
  --set image.repository=doeling/shipping-service \
  --set image.tag=latest \
  --set service.targetPort=8080 \
  --set ingress.enabled=true \
  --set ingress.hosts[0].host=shipping.konsolit.org \
  --set ingress.tls[0].secretName=shipping-tls \
  --set ingress.tls[0].hosts[0]=shipping.konsolit.org \
  --set env[0].name=SPRING_PROFILES_ACTIVE \
  --set env[0].value=production \
  --set resources.requests.cpu=100m \
  --set resources.requests.memory=256Mi \
  --set resources.limits.cpu=500m \
  --set resources.limits.memory=512Mi
```

---

## API Endpoints (Flows Service)

### Source Build
- `POST /api/flows/builds` - Create new build from source
- `GET /api/flows/builds/:id` - Get build status
- `GET /api/flows/builds/:id/logs` - Stream build logs
- `DELETE /api/flows/builds/:id` - Cancel build

### Image Deploy
- `POST /api/flows/deployments` - Deploy from image
- `GET /api/flows/deployments/:id` - Get deployment status
- `PUT /api/flows/deployments/:id` - Update deployment
- `DELETE /api/flows/deployments/:id` - Delete deployment

### App Templates
- `GET /api/flows/templates` - List available templates
- `GET /api/flows/templates/:id` - Get template details
- `POST /api/flows/templates/:id/generate` - Generate project from template
- `POST /api/flows/templates/:id/deploy` - Generate + Build + Deploy

---

## Database Schema (Flows)

### builds table
```sql
CREATE TABLE builds (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  git_url TEXT NOT NULL,
  git_revision VARCHAR(255) DEFAULT 'main',
  builder_name VARCHAR(255) NOT NULL,
  image_tag TEXT NOT NULL,
  status VARCHAR(50), -- pending, building, success, failed
  build_logs TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

### deployments table
```sql
CREATE TABLE deployments (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  namespace VARCHAR(255) DEFAULT 'default',
  image TEXT NOT NULL,
  helm_release_name VARCHAR(255),
  helm_values JSONB,
  status VARCHAR(50), -- deploying, running, failed, stopped
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

### templates table
```sql
CREATE TABLE templates (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  language VARCHAR(50), -- go, java, nodejs, python
  framework VARCHAR(100), -- spring-boot, gin, express
  description TEXT,
  template_path TEXT,
  icon_url TEXT,
  tags TEXT[],
  created_at TIMESTAMP DEFAULT NOW()
);
```

---

## UI Component Structure

```
flows-mfe/
  src/
    views/
      SourceBuild.vue      # View 1: Build from source
      ImageDeploy.vue      # View 2: Deploy from image
      AppTemplates.vue     # View 3: Template catalog
    components/
      BuildMonitor.vue     # Real-time build logs
      DeploymentForm.vue   # Common deployment configuration
      TemplateCard.vue     # Template selection card
      HelmValues.vue       # Helm values editor
```

---

## Implementation Priority

### Phase 1 (Current) ✅
- ✅ kpack integration
- ✅ ClusterBuilder (java-builder)
- ✅ Helm chart (plate-app)
- ✅ Basic deployment

### Phase 2 (Next)
- Source Build UI
- Image Deploy UI
- Helm chart deployment integration
- Build monitoring with logs

### Phase 3 (Future)
- App Templates catalog
- Template generation engine
- GitHub integration for pushing code
- Automatic build triggering

---

## Benefits

### For Developers
- **Zero Dockerfile needed** - Buildpacks auto-detect
- **Fast onboarding** - Templates with best practices
- **Consistent deployments** - Same Helm chart for all apps
- **GitOps ready** - All configs in Git

### For Platform Teams
- **Standardized builds** - kpack + Paketo Buildpacks
- **Centralized deployment** - One Helm chart to maintain
- **Automated security** - Base image and buildpack updates
- **Cost visibility** - OpenCost integration

---

## Next Steps

1. Implement Source Build API and UI
2. Add Build log streaming (WebSocket/SSE)
3. Implement Image Deploy flow
4. Design Template catalog UI
5. Build template generation engine
6. Integrate GitHub API for repo creation
