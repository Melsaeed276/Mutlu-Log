# Setting Up mutlu_log on GitHub

This guide will help you create a standalone GitHub repository for the mutlu_log package.

## Step 1: Create GitHub Repository

1. Go to [GitHub](https://github.com) and sign in
2. Click the "+" icon in the top right corner
3. Select "New repository"
4. Fill in the details:
   - **Repository name**: `mutlu_log`
   - **Description**: `A comprehensive Flutter logging utility with structured output, levels, tags, and multiple formats`
   - **Visibility**: Choose Public (recommended) or Private
   - **DO NOT** initialize with README, .gitignore, or license (we already have these)
5. Click "Create repository"

## Step 2: Update Repository URLs

After creating the repository, update the URLs in `pubspec.yaml`:

1. Replace `YOUR_USERNAME` in `pubspec.yaml` with your actual GitHub username
2. The URLs should look like:
   ```yaml
   homepage: https://github.com/yourusername/mutlu_log
   repository: https://github.com/yourusername/mutlu_log
   issue_tracker: https://github.com/yourusername/mutlu_log/issues
   ```

## Step 3: Initialize Git and Push

Run these commands in the `packages/mutlu_log` directory:

```bash
cd packages/mutlu_log

# Initialize git repository
git init

# Add all files
git add .

# Create initial commit
git commit -m "Initial commit: mutlu_log v1.0.0"

# Add remote repository (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/mutlu_log.git

# Rename branch to main (if needed)
git branch -M main

# Push to GitHub
git push -u origin main
```

## Step 4: Update Main App to Use GitHub Dependency

After pushing to GitHub, update your main app's `pubspec.yaml`:

### Option 1: Use GitHub dependency (Recommended)

```yaml
dependencies:
  mutlu_log:
    git:
      url: https://github.com/YOUR_USERNAME/mutlu_log.git
      ref: main  # or use a specific tag/commit for version pinning
```

### Option 2: Use pub.dev (After Publishing)

Once published to pub.dev:

```yaml
dependencies:
  mutlu_log: ^1.0.0
```

## Step 5: Create Release Tag (Optional but Recommended)

Create a version tag for the first release:

```bash
cd packages/mutlu_log

# Create and push tag
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

Then you can reference specific versions in your app:

```yaml
dependencies:
  mutlu_log:
    git:
      url: https://github.com/YOUR_USERNAME/mutlu_log.git
      ref: v1.0.0  # Pin to specific version
```

## Step 6: Publish to pub.dev (Optional)

If you want to publish to pub.dev for easier distribution:

1. Make sure your package is ready:
   ```bash
   flutter pub publish --dry-run
   ```

2. Update `pubspec.yaml` to allow publishing:
   ```yaml
   publish_to: https://pub.dev
   ```

3. Publish:
   ```bash
   flutter pub publish
   ```

## Troubleshooting

### Authentication Issues

If you get authentication errors when pushing:

1. **Use SSH instead of HTTPS**:
   ```bash
   git remote set-url origin git@github.com:YOUR_USERNAME/mutlu_log.git
   ```

2. **Or use GitHub CLI**:
   ```bash
   gh repo create mutlu_log --public --source=. --remote=origin --push
   ```

### Permission Denied

If you get permission errors, make sure:
- You're logged into GitHub
- You have write access to the repository
- Your SSH keys are set up (if using SSH)

## Next Steps

After setting up the repository:

1. ✅ Update README with correct GitHub URLs
2. ✅ Add GitHub Actions for CI/CD (optional)
3. ✅ Set up branch protection rules (optional)
4. ✅ Add contributors guide (optional)
5. ✅ Create issues template (optional)

## Using in Other Projects

Once the repository is set up, other Flutter projects can use it:

```yaml
dependencies:
  mutlu_log:
    git:
      url: https://github.com/YOUR_USERNAME/mutlu_log.git
      ref: main
```

Or after publishing to pub.dev:

```yaml
dependencies:
  mutlu_log: ^1.0.0
```

