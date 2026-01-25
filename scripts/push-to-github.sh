#!/bin/bash

# Plate Platform MFE - GitHub Push Script
# This script helps push all MFE projects to their respective GitHub repositories

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Plate Platform MFE - GitHub Push${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

# Array of MFEs with their GitHub repo URLs
declare -A MFES=(
    ["shell"]="git@github.com:plate-platform/shell.git"
    ["origin-mfe"]="git@github.com:plate-platform/origin-mfe.git"
    ["workloads-mfe"]="git@github.com:plate-platform/workloads-mfe.git"
    ["assure-mfe"]="git@github.com:plate-platform/assure-mfe.git"
    ["flows-mfe"]="git@github.com:plate-platform/flows-mfe.git"
    ["plateai-mfe"]="git@github.com:plate-platform/plateai-mfe.git"
)

# Function to push a single MFE
push_mfe() {
    local mfe_name=$1
    local repo_url=$2
    local mfe_dir="$BASE_DIR/$mfe_name"

    echo -e "${BLUE}Processing: $mfe_name${NC}"
    echo "Directory: $mfe_dir"
    echo "Repository: $repo_url"
    echo ""

    if [ ! -d "$mfe_dir" ]; then
        echo -e "${RED}Error: Directory not found: $mfe_dir${NC}"
        return 1
    fi

    cd "$mfe_dir"

    # Check if git is initialized
    if [ ! -d ".git" ]; then
        echo -e "${RED}Error: Not a git repository${NC}"
        return 1
    fi

    # Check if remote 'origin' exists
    if git remote get-url origin &>/dev/null; then
        echo "Remote 'origin' already exists: $(git remote get-url origin)"
        read -p "Do you want to update it? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git remote set-url origin "$repo_url"
            echo -e "${GREEN}✓ Updated remote URL${NC}"
        fi
    else
        git remote add origin "$repo_url"
        echo -e "${GREEN}✓ Added remote 'origin'${NC}"
    fi

    # Show current status
    echo ""
    echo "Git status:"
    git status --short

    # Ask to push
    echo ""
    read -p "Push to GitHub? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Check if branch exists on remote
        if git ls-remote --heads origin main | grep main &>/dev/null; then
            echo "Pushing to existing main branch..."
            git push origin main
        else
            echo "Pushing to new main branch..."
            git push -u origin main
        fi
        echo -e "${GREEN}✓ Successfully pushed $mfe_name${NC}"
    else
        echo "Skipped push for $mfe_name"
    fi

    echo ""
    echo "---"
    echo ""
}

# Main execution
echo "This script will push the following MFEs to GitHub:"
echo ""
for mfe in "${!MFES[@]}"; do
    echo "  - $mfe → ${MFES[$mfe]}"
done
echo ""

read -p "Continue? (y/n): " -n 1 -r
echo
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Process each MFE
for mfe in "${!MFES[@]}"; do
    push_mfe "$mfe" "${MFES[$mfe]}"
done

echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}All done!${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo "Next steps:"
echo "1. Go to https://github.com/plate-platform to verify all repos"
echo "2. Configure branch protection rules if needed"
echo "3. Set up CI/CD pipelines for each MFE"
