#!/bin/bash

# Setup script for creating mutlu_log GitHub repository
# Usage: ./setup_github.sh YOUR_GITHUB_USERNAME

set -e

GITHUB_USERNAME=$1

if [ -z "$GITHUB_USERNAME" ]; then
    echo "Error: GitHub username required"
    echo "Usage: ./setup_github.sh YOUR_GITHUB_USERNAME"
    exit 1
fi

echo "🚀 Setting up mutlu_log GitHub repository..."
echo ""

# Check if gh CLI is installed
if command -v gh &> /dev/null; then
    echo "✅ GitHub CLI found"
    
    # Check if logged in
    if gh auth status &> /dev/null; then
        echo "✅ GitHub CLI authenticated"
        
        # Create repository
        echo "📦 Creating GitHub repository..."
        gh repo create mutlu_log \
            --public \
            --description "A comprehensive Flutter logging utility with structured output, levels, tags, and multiple formats" \
            --source=. \
            --remote=origin \
            --push
        
        echo ""
        echo "✅ Repository created and code pushed!"
        echo "🔗 Repository URL: https://github.com/$GITHUB_USERNAME/mutlu_log"
        
        # Create initial tag
        echo ""
        read -p "Create version tag v1.0.0? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git tag -a v1.0.0 -m "Release version 1.0.0"
            git push origin v1.0.0
            echo "✅ Tag v1.0.0 created and pushed"
        fi
        
    else
        echo "❌ GitHub CLI not authenticated. Please run: gh auth login"
        exit 1
    fi
else
    echo "⚠️  GitHub CLI not found. Using manual setup..."
    echo ""
    echo "Please follow these steps:"
    echo ""
    echo "1. Create repository on GitHub: https://github.com/new"
    echo "   - Name: mutlu_log"
    echo "   - Description: A comprehensive Flutter logging utility"
    echo "   - Public/Private: Your choice"
    echo "   - DO NOT initialize with README/gitignore/license"
    echo ""
    echo "2. Run these commands:"
    echo ""
    echo "   git init"
    echo "   git add ."
    echo "   git commit -m 'Initial commit: mutlu_log v1.0.0'"
    echo "   git branch -M main"
    echo "   git remote add origin https://github.com/$GITHUB_USERNAME/mutlu_log.git"
    echo "   git push -u origin main"
    echo ""
    echo "3. Update pubspec.yaml with your GitHub username"
    echo ""
    exit 0
fi

# Update pubspec.yaml with GitHub username
echo ""
echo "📝 Updating pubspec.yaml with GitHub URLs..."
sed -i.bak "s/YOUR_USERNAME/$GITHUB_USERNAME/g" pubspec.yaml
rm -f pubspec.yaml.bak

echo "✅ pubspec.yaml updated!"
echo ""
echo "🎉 Setup complete!"
echo ""
echo "Next steps:"
echo "1. Update your main app's pubspec.yaml to use:"
echo "   mutlu_log:"
echo "     git:"
echo "       url: https://github.com/$GITHUB_USERNAME/mutlu_log.git"
echo "       ref: main"
echo ""
echo "2. Run 'flutter pub get' in your main app"
echo ""

