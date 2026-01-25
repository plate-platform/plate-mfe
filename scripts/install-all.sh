#!/bin/bash

echo "📦 Installing dependencies for all MFEs..."
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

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
