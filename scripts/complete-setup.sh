#!/bin/bash

# Plate Platform MFE - Complete Setup Script
# Creates repos via GitHub CLI and sets up git submodule architecture

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Plate Platform MFE - Complete Setup${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo -e "${RED}GitHub CLI (gh) is not installed!${NC}"
    echo "Install it with: brew install gh"
    echo "Then authenticate with: gh auth login"
    exit 1
fi

# Check if authenticated
if ! gh auth status &> /dev/null; then
    echo -e "${YELLOW}Not authenticated with GitHub CLI${NC}"
    echo "Please run: gh auth login"
    exit 1
fi

echo -e "${GREEN}✓ GitHub CLI is installed and authenticated${NC}"
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

# Repositories to create
declare -a REPOS=(
    "shell"
    "origin-mfe"
    "workloads-mfe"
    "assure-mfe"
    "flows-mfe"
    "plateai-mfe"
    "plate-mfe"
)

# Step 1: Create GitHub repositories
echo -e "${BLUE}Step 1: Creating GitHub repositories${NC}"
echo ""

for repo in "${REPOS[@]}"; do
    echo "Creating repo: plate-platform/$repo"
    
    if gh repo view plate-platform/$repo &> /dev/null; then
        echo -e "${YELLOW}  → Repository already exists${NC}"
    else
        gh repo create plate-platform/$repo \
            --private \
            --description "Plate Platform MFE - $repo" \
            || echo -e "${RED}  → Failed to create (may already exist)${NC}"
        echo -e "${GREEN}  → Created successfully${NC}"
    fi
    echo ""
done

# Step 2: Push individual MFEs
echo -e "${BLUE}Step 2: Pushing MFE repositories${NC}"
echo ""

declare -A MFE_DIRS=(
    ["shell"]="shell"
    ["origin-mfe"]="origin-mfe"
    ["workloads-mfe"]="workloads-mfe"
    ["assure-mfe"]="assure-mfe"
    ["flows-mfe"]="flows-mfe"
    ["plateai-mfe"]="plateai-mfe"
)

for mfe in "${!MFE_DIRS[@]}"; do
    dir="${MFE_DIRS[$mfe]}"
    echo -e "${BLUE}Pushing: $mfe${NC}"
    
    cd "$BASE_DIR/$dir"
    
    # Set remote if not already set
    git remote add origin git@github.com:plate-platform/$mfe.git 2>/dev/null || \
        git remote set-url origin git@github.com:plate-platform/$mfe.git
    
    # Push to GitHub
    if git push -u origin main 2>&1; then
        echo -e "${GREEN}  ✓ Successfully pushed $mfe${NC}"
    else
        echo -e "${RED}  ✗ Failed to push $mfe${NC}"
    fi
    echo ""
done

# Step 3: Remove MFE directories from parent (they'll become submodules)
echo -e "${BLUE}Step 3: Preparing for submodule architecture${NC}"
echo ""

cd "$BASE_DIR"

# Remove MFE directories from git tracking (but keep them on disk temporarily)
for dir in shell origin-mfe workloads-mfe assure-mfe flows-mfe plateai-mfe; do
    if [ -d "$dir" ]; then
        echo "Removing $dir from parent repo tracking..."
        git rm -r --cached "$dir" 2>/dev/null || true
    fi
done

# Create temporary backup
echo "Creating temporary backup..."
mkdir -p /tmp/plate-mfe-backup
for dir in shell origin-mfe workloads-mfe assure-mfe flows-mfe plateai-mfe; do
    if [ -d "$dir" ]; then
        mv "$dir" /tmp/plate-mfe-backup/
    fi
done

# Commit the removal
git add -A
git commit -m "Prepare for submodule architecture" || true

# Step 4: Add MFEs as submodules
echo -e "${BLUE}Step 4: Adding MFEs as git submodules${NC}"
echo ""

git submodule add git@github.com:plate-platform/shell.git shell
git submodule add git@github.com:plate-platform/origin-mfe.git origin-mfe
git submodule add git@github.com:plate-platform/workloads-mfe.git workloads-mfe
git submodule add git@github.com:plate-platform/assure-mfe.git assure-mfe
git submodule add git@github.com:plate-platform/flows-mfe.git flows-mfe
git submodule add git@github.com:plate-platform/plateai-mfe.git plateai-mfe

echo -e "${GREEN}✓ All submodules added${NC}"
echo ""

# Commit submodules
git add .gitmodules shell origin-mfe workloads-mfe assure-mfe flows-mfe plateai-mfe
git commit -m "Add MFEs as git submodules"

# Step 5: Push parent repo
echo -e "${BLUE}Step 5: Pushing parent repository${NC}"
echo ""

git remote add origin git@github.com:plate-platform/plate-mfe.git 2>/dev/null || \
    git remote set-url origin git@github.com:plate-platform/plate-mfe.git

git push -u origin main

echo -e "${GREEN}✓ Parent repository pushed${NC}"
echo ""

# Cleanup
rm -rf /tmp/plate-mfe-backup

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}Setup Complete! 🎉${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo "Repository structure:"
echo "  https://github.com/plate-platform/plate-mfe (parent with submodules)"
echo "  https://github.com/plate-platform/shell"
echo "  https://github.com/plate-platform/origin-mfe"
echo "  https://github.com/plate-platform/workloads-mfe"
echo "  https://github.com/plate-platform/assure-mfe"
echo "  https://github.com/plate-platform/flows-mfe"
echo "  https://github.com/plate-platform/plateai-mfe"
echo ""
echo "To clone the full project with submodules:"
echo "  git clone --recursive git@github.com:plate-platform/plate-mfe.git"
echo ""
echo "To update submodules:"
echo "  git submodule update --remote --merge"
