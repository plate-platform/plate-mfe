#!/bin/bash

echo "📦 Installing dependencies for all MFEs..."
echo ""

BASE_DIR="/Users/bramha/development/workspace/plate-platform/plate-mfe"

cd "$BASE_DIR"

# Install for each MFE
for mfe in shell origin-mfe workloads-mfe assure-mfe flows-mfe plateai-mfe; do
    echo "Installing $mfe..."
    cd "$BASE_DIR/$mfe"
    npm install
    echo "✓ $mfe complete"
    echo ""
done

echo "✅ All dependencies installed!"
echo ""
echo "Now run: ./scripts/dev-all.sh"
