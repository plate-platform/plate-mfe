# Quick GitHub Setup Guide

## The repos don't exist yet. Here's how to create them:

### Option 1: Via GitHub Web (Easiest)

Go to https://github.com/organizations/plate-platform/repositories/new

Create these 7 repos (one at a time):
1. **shell**
2. **origin-mfe**
3. **workloads-mfe**
4. **assure-mfe**
5. **flows-mfe**
6. **plateai-mfe**
7. **plate-mfe** (parent repo with submodules)

For each:
- Set as **Private**
- **DO NOT** initialize with README, .gitignore, or license
- Just click "Create repository"

### Option 2: Via GitHub CLI (If installed)

```bash
brew install gh
gh auth login

# Then create all repos:
gh repo create plate-platform/shell --private
gh repo create plate-platform/origin-mfe --private
gh repo create plate-platform/workloads-mfe --private
gh repo create plate-platform/assure-mfe --private
gh repo create plate-platform/flows-mfe --private
gh repo create plate-platform/plateai-mfe --private
gh repo create plate-platform/plate-mfe --private
```

### After Creating Repos, Push Everything:

```bash
cd /Users/bramha/development/workspace/plate-platform/plate-mfe
./scripts/simple-push.sh
```

Or manually:
```bash
cd shell && git push -u origin main
cd ../origin-mfe && git push -u origin main
cd ../workloads-mfe && git push -u origin main
cd ../assure-mfe && git push -u origin main
cd ../flows-mfe && git push -u origin main
cd ../plateai-mfe && git push -u origin main
```

### Then Setup Submodules:

After all MFEs are pushed, run the submodule setup in the next step.
