#!/bin/bash
echo "📦 Building all Plate Platform services..."

# Function to build a service
build_service() {
  local service=$1
  local path=$2
  
  if [ -d "$path" ]; then
    echo ""
    echo "🔨 Building $service..."
    cd "$path" || exit
    npm run build
    if [ $? -eq 0 ]; then
      echo "✅ $service built successfully"
    else
      echo "❌ Failed to build $service"
      exit 1
    fi
    cd - > /dev/null || exit
  else
    echo "⚠️  $service directory not found: $path"
  fi
}

# Build all services
build_service "Shell" "shell"

# Uncomment when MFEs are created
# build_service "Infrastructure MFE" "infrastructure-mfe"
# build_service "Flows MFE" "flows-mfe"
# build_service "Assure MFE" "assure-mfe"
# build_service "Workloads MFE" "workloads-mfe"

echo ""
echo "✅ All services built successfully!"
echo "📁 Build outputs are in each service's dist/ directory"
