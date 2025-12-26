#!/bin/bash

# Script to create GitHub repository and push mutlu_log
# Usage: ./create_github_repo.sh YOUR_GITHUB_USERNAME [GITHUB_TOKEN]

set -e

GITHUB_USERNAME=$1
GITHUB_TOKEN=$2

if [ -z "$GITHUB_USERNAME" ]; then
    echo "Error: GitHub username required"
    echo "Usage: ./create_github_repo.sh YOUR_GITHUB_USERNAME [GITHUB_TOKEN]"
    exit 1
fi

echo "🚀 Creating GitHub repository for mutlu_log..."
echo ""

# Update pubspec.yaml with GitHub username
echo "📝 Updating pubspec.yaml with GitHub URLs..."
sed -i.bak "s/YOUR_USERNAME/$GITHUB_USERNAME/g" pubspec.yaml
rm -f pubspec.yaml.bak
echo "✅ Updated pubspec.yaml"

# Create repository via GitHub API if token is provided
if [ -n "$GITHUB_TOKEN" ]; then
    echo ""
    echo "📦 Creating repository on GitHub via API..."
    
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
        -H "Authorization: token $GITHUB_TOKEN" \
        -H "Accept: application/vnd.github.v3+json" \
        https://api.github.com/user/repos \
        -d "{
            \"name\": \"mutlu_log\",
            \"description\": \"A comprehensive Flutter logging utility with structured output, levels, tags, and multiple formats\",
            \"private\": false,
            \"auto_init\": false
        }")
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')
    
    if [ "$HTTP_CODE" = "201" ]; then
        echo "✅ Repository created successfully!"
    elif [ "$HTTP_CODE" = "422" ]; then
        echo "⚠️  Repository might already exist, continuing..."
    else
        echo "❌ Failed to create repository. HTTP Code: $HTTP_CODE"
        echo "Response: $BODY"
        echo ""
        echo "Please create the repository manually at: https://github.com/new"
        echo "Then run: git remote add origin https://github.com/$GITHUB_USERNAME/mutlu_log.git"
        echo "And: git push -u origin main"
        exit 1
    fi
else
    echo ""
    echo "⚠️  No GitHub token provided. Please create the repository manually:"
    echo "   1. Go to: https://github.com/new"
    echo "   2. Repository name: mutlu_log"
    echo "   3. Description: A comprehensive Flutter logging utility"
    echo "   4. Choose Public"
    echo "   5. DO NOT initialize with README/gitignore/license"
    echo "   6. Click 'Create repository'"
    echo ""
    read -p "Press Enter after you've created the repository..."
fi

# Add remote and push
echo ""
echo "🔗 Adding remote repository..."
git remote add origin https://github.com/$GITHUB_USERNAME/mutlu_log.git 2>/dev/null || \
    git remote set-url origin https://github.com/$GITHUB_USERNAME/mutlu_log.git

echo "✅ Remote added"

echo ""
echo "📤 Pushing to GitHub..."
git push -u origin main

echo ""
echo "🏷️  Creating version tag..."
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0

echo ""
echo "🎉 Success! Repository is now available at:"
echo "   https://github.com/$GITHUB_USERNAME/mutlu_log"
echo ""
echo "📋 Next steps:"
echo "   1. Update your edu-station app's pubspec.yaml:"
echo "      mutlu_log:"
echo "        git:"
echo "          url: https://github.com/$GITHUB_USERNAME/mutlu_log.git"
echo "          ref: main"
echo ""
echo "   2. Run 'flutter pub get' in your edu-station app"

