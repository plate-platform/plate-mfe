#!/bin/bash

# Simple push script - assumes repos are already created on GitHub
# Create repos manually at: https://github.com/organizations/plate-platform/repositories/new

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}Pushing MFE repositories to GitHub...${NC}"
echo ""

# Push each MFE
echo -e "${BLUE}[1/6] Pushing shell...${NC}"
cd "$BASE_DIR/shell"
git push -u origin main && echo -e "${GREEN}✓ shell pushed${NC}" || echo -e "${RED}✗ shell failed${NC}"
echo ""

echo -e "${BLUE}[2/6] Pushing origin-mfe...${NC}"
cd "$BASE_DIR/origin-mfe"
git push -u origin main && echo -e "${GREEN}✓ origin-mfe pushed${NC}" || echo -e "${RED}✗ origin-mfe failed${NC}"
echo ""

echo -e "${BLUE}[3/6] Pushing workloads-mfe...${NC}"
cd "$BASE_DIR/workloads-mfe"
git push -u origin main && echo -e "${GREEN}✓ workloads-mfe pushed${NC}" || echo -e "${RED}✗ workloads-mfe failed${NC}"
echo ""

echo -e "${BLUE}[4/6] Pushing assure-mfe...${NC}"
cd "$BASE_DIR/assure-mfe"
git push -u origin main && echo -e "${GREEN}✓ assure-mfe pushed${NC}" || echo -e "${RED}✗ assure-mfe failed${NC}"
echo ""

echo -e "${BLUE}[5/6] Pushing flows-mfe...${NC}"
cd "$BASE_DIR/flows-mfe"
git push -u origin main && echo -e "${GREEN}✓ flows-mfe pushed${NC}" || echo -e "${RED}✗ flows-mfe failed${NC}"
echo ""

echo -e "${BLUE}[6/6] Pushing plateai-mfe...${NC}"
cd "$BASE_DIR/plateai-mfe"
git push -u origin main && echo -e "${GREEN}✓ plateai-mfe pushed${NC}" || echo -e "${RED}✗ plateai-mfe failed${NC}"
echo ""

echo -e "${GREEN}All MFEs pushed!${NC}"
