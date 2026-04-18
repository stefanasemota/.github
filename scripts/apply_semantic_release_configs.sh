#!/bin/bash
# Global Semantic Release & Governance Sanitizer
# Optimized for Symphony Governance Baseline

REPOS=("NaijaSpeak" "aqualog" "G-Kicker-Coach" "refine-ai")
BASE_DIR="/Users/aostefan/Developer"

for REPO in "${REPOS[@]}"; do
  DIR="$BASE_DIR/$REPO"
  echo ">>> Processing $REPO..."

  if [ ! -d "$DIR" ]; then
    echo "Directory $DIR does not exist. Skipping."
    continue
  fi

  # 1. Update .releaserc / .releaserc.json
  # Standardize all to .releaserc for consistency
  if [ -f "$DIR/.releaserc.json" ]; then
    rm "$DIR/.releaserc.json"
  fi
  
  cat << 'RC' > "$DIR/.releaserc"
{
  "branches": ["main", "master"],
  "plugins": [
    "@semantic-release/commit-analyzer",
    "@semantic-release/release-notes-generator",
    "@semantic-release/changelog",
    ["@semantic-release/npm", {
      "npmPublish": false
    }],
    "@semantic-release/github",
    ["@semantic-release/git", {
      "assets": ["package.json", "package-lock.json", "CHANGELOG.md"],
      "message": "chore(release): \${nextRelease.version} [skip ci]\n\n\${nextRelease.notes}"
    }]
  ]
}
RC

  # 2. Sanitize CI/CD YAMLs (Remove --dry-run and fix tokens)
  FILES=("$DIR/.gitlab-ci.yml" $(find "$DIR/.github/workflows" -name "*.yml" 2>/dev/null))
  
  for FILE in "${FILES[@]}"; do
    if [ -f "$FILE" ]; then
      echo "  Sanitizing $FILE..."
      # Remove --dry-run from commands
      sed -i '' 's/ --dry-run//g' "$FILE"
      # Remove " (Dry Run)" from names/titles
      sed -i '' 's/ (Dry Run)//g' "$FILE"
      # Switch tokens
      sed -i '' 's/GITLAB_TOKEN/GITHUB_TOKEN/g' "$FILE"
      # Clean up comments as requested by user
      sed -i '' 's/# Change --dry-run to full release once verified/# --dry-run removed for live release/g' "$FILE"
    fi
  done

  # 3. Add Governance Hook if missing
  mkdir -p "$DIR/.github/workflows"
  GOV_FILE="$DIR/.github/workflows/ci.yml"
  if [ ! -f "$GOV_FILE" ] || ! grep -q "standard-check.yml" "$GOV_FILE"; then
    cat << 'GOV' > "$GOV_FILE"
name: "Continuous Integration"
on:
  push:
    branches: [ "main", "master", "development" ]
  pull_request:
    branches: [ "main", "master" ]

jobs:
  governance:
    uses: stefanasemota/.github/.github/workflows/standard-check.yml@main
GOV
    echo "  Applied Governance Hook to $REPO"
  fi

  # 4. Sync package dependencies
  if [ -f "$DIR/package.json" ]; then
    cd "$DIR"
    echo "  Syncing dependencies..."
    # Ensure npm is in PATH or use absolute path
    PATH=$PATH:/usr/local/bin:/opt/homebrew/bin npm i -D @semantic-release/github @semantic-release/npm @semantic-release/git --silent
    cd - > /dev/null
  fi

done

echo "Sanitization and Governance sync complete."
