# Plate MFE - Multi-stage build for shell + all MFEs
# Build context: plate-mfe/

# ─── Origin MFE ───────────────────────────────────────────────────────────────
FROM node:20-alpine AS origin-builder
WORKDIR /app
COPY origin-mfe/package*.json ./
RUN npm ci
COPY origin-mfe/ .
RUN npm run build -- --base=/mfe/origin/

# ─── Workloads MFE ────────────────────────────────────────────────────────────
FROM node:20-alpine AS workloads-builder
WORKDIR /app
COPY workloads-mfe/package*.json ./
RUN npm ci
COPY workloads-mfe/ .
RUN npm run build -- --base=/mfe/workloads/

# ─── Assure MFE ───────────────────────────────────────────────────────────────
FROM node:20-alpine AS assure-builder
WORKDIR /app/shell-sdk
COPY shell-sdk/ .
RUN npm ci
WORKDIR /app/assure-mfe
COPY assure-mfe/package*.json ./
RUN npm ci
COPY assure-mfe/ .
RUN npm run build -- --base=/mfe/assure/

# ─── Flows MFE ────────────────────────────────────────────────────────────────
FROM node:20-alpine AS flows-builder
WORKDIR /app
COPY flows-mfe/package*.json ./
RUN npm ci
COPY flows-mfe/ .
RUN npm run build -- --base=/mfe/flows/

# ─── PlateAI MFE ──────────────────────────────────────────────────────────────
FROM node:20-alpine AS plateai-builder
WORKDIR /app
COPY plateai-mfe/package*.json ./
RUN npm ci
COPY plateai-mfe/ .
RUN npm run build -- --base=/mfe/plateai/

# ─── Chat MFE (assistant panel) ─────────────────────────────────────────────
FROM node:20-alpine AS chat-builder
WORKDIR /app
COPY chat-mfe/package*.json ./
RUN npm ci
COPY chat-mfe/ .
RUN npm run build -- --base=/mfe/chat/

# ─── Shell ────────────────────────────────────────────────────────────────────
FROM node:20-alpine AS shell-builder
WORKDIR /app/shell-sdk
COPY shell-sdk/ .
RUN npm ci
WORKDIR /app/shell
COPY shell/package*.json ./
RUN npm ci
COPY shell/ .
RUN npm run build

# ─── Production: nginx serving shell + all MFEs ───────────────────────────────
FROM nginx:alpine

# Shell at root
COPY --from=shell-builder /app/shell/dist /usr/share/nginx/html

# MFEs at sub-paths
COPY --from=origin-builder    /app/dist /usr/share/nginx/html/mfe/origin
COPY --from=workloads-builder /app/dist /usr/share/nginx/html/mfe/workloads
COPY --from=assure-builder    /app/assure-mfe/dist /usr/share/nginx/html/mfe/assure
COPY --from=flows-builder     /app/dist /usr/share/nginx/html/mfe/flows
COPY --from=plateai-builder   /app/dist /usr/share/nginx/html/mfe/plateai
COPY --from=chat-builder      /app/dist /usr/share/nginx/html/mfe/chat

# nginx config: SPA fallback for shell and each MFE sub-path
RUN cat > /etc/nginx/conf.d/default.conf <<'EOF'
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;

    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Health check
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }

    # MFE sub-apps (each needs SPA fallback to its own index.html)
    location /mfe/origin/ {
        try_files $uri $uri/ /mfe/origin/index.html;
    }

    location /mfe/workloads/ {
        try_files $uri $uri/ /mfe/workloads/index.html;
    }

    location /mfe/assure/ {
        try_files $uri $uri/ /mfe/assure/index.html;
    }

    location /mfe/flows/ {
        try_files $uri $uri/ /mfe/flows/index.html;
    }

    location /mfe/plateai/ {
        try_files $uri $uri/ /mfe/plateai/index.html;
    }

    # Shell SPA fallback (must be last)
    location / {
        try_files $uri $uri/ /index.html;
    }
}
EOF

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
