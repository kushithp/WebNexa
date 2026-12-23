# Push WebNexa Monorepo to GitHub

## Prerequisites
- Git installed: `git --version`
- GitHub account
- Personal Access Token (PAT) or GitHub CLI authenticated

## Step 1: Initialize Git Repository

Open PowerShell and run:

```powershell
# Navigate to the monorepo
cd "D:\Project\ManagementApp"

# Initialize git
git init

# Add all files
git add .

# Create initial commit
git commit -m "WebNexa monorepo initial setup - Phase 1 & 2: Project planning + Supabase backend"
```

## Step 2: Create GitHub Repository

1. Go to: https://github.com/new
2. Repository name: `WebNexa`
3. Description: `Multi-tenant SaaS platform for business websites and mobile management`
4. Visibility: Choose Private or Public
5. **Do NOT** initialize with README, .gitignore, or license
6. Click "Create repository"

## Step 3: Add Remote and Push

```powershell
# Add the GitHub remote (use your PAT as password when prompted)
git remote add origin https://github.com/kushithp/WebNexa.git

# Rename branch to main
git branch -M main

# Push to GitHub (you'll be prompted for GitHub credentials)
git push -u origin main
```

## Step 4: Authenticate with GitHub

### Option A: Personal Access Token (PAT)
1. Generate PAT at: https://github.com/settings/tokens
2. Select scopes: `repo` (Full control of private repositories)
3. Use the token when prompted for password

### Option B: GitHub CLI
```powershell
# Install and authenticate
winget install GitHub.cli
gh auth login

# Then push
git push -u origin main
```

### Option C: Credential Manager
- Windows Credential Manager will store your GitHub credentials
- You'll only need to authenticate once

## Repository Structure Being Pushed

```
WebNexa/                    # GitHub repo root
├── pnpm-workspace.yaml     # pnpm workspace configuration
├── package.json            # Root package.json with workspaces
├── supabase/             # Backend schema and configuration
│   ├── schema.sql
│   ├── migrations/
│   │   └── 20241223_initial_schema.sql
│   ├── README.md
│   ├── functions/
│   │   └── get-plans.js
│   ├── config-flutter.md
│   └── config-admin.md
├── webnexa-ts/           # Shared TypeScript types package
│   ├── package.json
│   ├── tsconfig.json
│   └── src/
│       ├── index.ts
│       └── types/
│           └── index.ts
├── webnexa-websites/     # Next.js restaurant website
│   ├── package.json
│   ├── next.config.js
│   ├── tailwind.config.js
│   └── src/
│       ├── app/
│       │   ├── layout.tsx
│       │   └── page.tsx
│       └── components/
│           ├── restaurant/
│           │   ├── hero-section.tsx
│           │   ├── about-section.tsx
│           │   ├── products-section.tsx
│           │   ├── category-nav.tsx
│           │   ├── contact-section.tsx
│           │   └── footer.tsx
│       └── globals.css
├── webnexa-mobile/       # Flutter mobile app
│   ├── pubspec.yaml
│   └── lib/
│       ├── main.dart
│       ├── core/
│       │   ├── router/
│       │   │   └── app_router.dart
│       │   ├── theme/
│       │   │   └── app_theme.dart
│       │   ├── widgets/
│       │   │   └── custom_app_bar.dart
│       │   └── features/
│           ├── auth/
│           │   └── login_screen.dart
│           └── dashboard/
│               └── dashboard_screen.dart
└── webnexa-admin/        # Next.js admin dashboard
    ├── package.json
    ├── next.config.js
    ├── tailwind.config.js
    └── src/
        └── app/
            └── page.tsx
```

## Step 5: Verify the Push

Visit your repository at:
https://github.com/kushithp/WebNexa

You should see all the files and directories from the WebNexa monorepo.

## Step 6: Add .gitignore (Recommended)

After pushing, you may want to add a .gitignore file. Create it in the root:

```powershell
# Navigate to repo root
cd "D:\Project\ManagementApp"

# Create .gitignore
echo "node_modules/" > .gitignore
echo "*.flutter." >> .gitignore
echo "*.iml" >> .gitignore
echo ".dart_tool/" >> .gitignore
echo "flutter/" >> .gitignore
echo "**.preserve" >> .gitignore
echo ".DS_Store" >> .gitignore
git add .gitignore
git commit -m "Add .gitignore"
git push
```

## Important Notes

⚠️ **Security:**
- Never commit `service_role` keys or passwords
- Environment variables should be in `.env` files
- Add `.env*` to `.gitignore`

⚠️ **Large Files:**
- Flutter builds generate large `.apk` and `.ipa` files
- These should be gitignored and built CI/CD

⚠️ **Branch Protection:**
- Consider setting up branch protection rules on GitHub
- Require PR reviews before merging
- Require status checks

📁 **Folder Structure:**
- The workspace folder is `D:\Project\ManagementApp`
- All finished files should go there
- The outputs folder is separate: `C:\Users\kushi\AppData\Local\Claude-3p\...`

## Troubleshooting

**If you get "remote origin already exists":**
```powershell
git remote remove origin
git remote add origin https://github.com/kushithp/WebNexa.git
git push -u origin main
```

**If you get "fatal: refusing to merge unrelated histories":**
```powershell
git pull origin main --allow-unrelated-histories
git push -u origin main
```

**If push is rejected:**
```powershell
# Force push (use with caution - overwrites remote history)
git push -u origin main --force
```

## After Push

Once pushed to GitHub, you can:
1. Enable GitHub Actions for CI/CD
2. Set up Supabase production project
3. Configure Vercel for Next.js deployments
4. Set up Cloudflare DNS
5. Begin Phase 3: First business website development