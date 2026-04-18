#!/bin/bash
# Apply Semantic Release Configs to AquaLog, G-Kicker-Coach, and refine-ai

REPOS=("aqualog" "G-Kicker-Coach" "refine-ai")
BASE_DIR="/Users/aostefan/Developer"

for REPO in "${REPOS[@]}"; do
  DIR="$BASE_DIR/$REPO"
  echo "Processing $REPO..."

  if [ ! -d "$DIR" ]; then
    echo "Directory $DIR does not exist. Skipping."
    continue
  fi

  # 1. Update .releaserc
  if [ -f "$DIR/.releaserc" ]; then
    # Create the new content
    cat << 'EOF' > "$DIR/.releaserc"
{
  "branches": ["main"],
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
      "message": "chore(release): ${nextRelease.version} [skip ci]\n\n${nextRelease.notes}"
    }]
  ]
}
EOF
    echo "Updated .releaserc in $REPO"
  fi

  # 2. Update .gitlab-ci.yml
  if [ -f "$DIR/.gitlab-ci.yml" ]; then
    sed -i '' 's/GITLAB_TOKEN/GITHUB_TOKEN/g' "$DIR/.gitlab-ci.yml"
    echo "Updated GITLAB_TOKEN to GITHUB_TOKEN in $REPO/.gitlab-ci.yml"
  fi

  # 3. Add packages to package.json
  if [ -f "$DIR/package.json" ]; then
    cd "$DIR"
    # Using npm to install directly
    echo "Installing semantic-release plugins in $REPO..."
    npm i -D @semantic-release/github @semantic-release/npm @semantic-release/git --silent
    cd - >/dev/null
  fi

  # 4. Let the user know they need to manually insert the Footer.tsx
  echo "=> WARNING: Please manually copy 'src/components/Footer.tsx' from NaijaSpeak into $REPO and integrate it into its App Shell."

done

echo "Done."
