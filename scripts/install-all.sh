#!/bin/bash

echo "📦 Installing dependencies for all MFEs..."
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

cd "$BASE_DIR"

# Install root dependencies (concurrently for dev script)
echo "Installing root dependencies..."
npm install
echo "✓ root complete"
echo ""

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
echo "Now run: npm run dev   (from plate-mfe root)"
echo "      or: ./scripts/dev-all.sh   (background logs)"
