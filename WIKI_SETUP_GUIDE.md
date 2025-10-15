# GitHub Wiki Setup Guide

**How to create and populate the GitHub Wiki for Feature Permissions Framework**

---

## 📋 Overview

This guide will help you set up a complete GitHub Wiki from the markdown files in this folder.

### What's Included

- ✅ **Home.md** - Wiki home page with navigation
- ✅ **\_Sidebar.md** - Navigation sidebar for all pages
- ✅ **16 wiki pages** - Complete documentation
- ✅ **Automated setup script** - Clone and populate wiki

---

## 🚀 Quick Setup (5 Minutes)

### Option 1: Automated Setup (Recommended)

```bash
# 1. Clone the wiki repository
git clone https://github.com/your-org/your-repo.wiki.git
cd your-repo.wiki

# 2. Copy all wiki files
cp /Users/daljeetsingh/Highlevel/ghl-revex-backend/apps/feature-permissions/documentation/github-wiki/*.md .

# 3. Commit and push
git add .
git commit -m "Initialize Feature Permissions Framework wiki"
git push origin master
```

**Done!** Your wiki is now live at `https://github.com/your-org/your-repo/wiki`

### Option 2: Manual Setup via GitHub UI

1. Go to your repository on GitHub
2. Click **Wiki** tab
3. Click **Create the first page**
4. Copy content from `Home.md`
5. Save as "Home"
6. Repeat for each `.md` file (remove `.md` extension when creating pages)

---

## 📂 File Structure

```
github-wiki/
├── Home.md                          → Wiki home page
├── _Sidebar.md                      → Navigation sidebar
├── Quick-Start-Guide.md             → 5-minute quick start
├── Core-Concepts.md                 → Permissions, roles, scopes
├── JWT-Authentication.md            → JWT token system
├── RBAC-Core.md                     → Permission checks and roles
├── Dynamic-UI-Components.md         → Dynamic navigation
├── Implementation-Guide.md          → Step-by-step implementation
├── Navigation-Migration-Guide.md    → Migration from hardcoded nav
├── Frontend-Integration.md          → React hooks and components
├── Backend-Integration.md           → NestJS decorators and guards
├── API-Reference.md                 → All API endpoints
├── Permission-Tokens.md             → All 1,178 permission tokens
├── Use-Cases.md                     → Real-world examples
├── Best-Practices.md                → Patterns and recommendations
├── Architecture.md                  → System architecture
├── Migration-from-Legacy.md         → Legacy migration
├── Troubleshooting.md               → Common issues
├── FAQ.md                           → Frequently asked questions
└── Quick-Reference.md               → Command cheat sheet
```

---

## 📝 Page Naming Conventions

GitHub Wiki converts file names to page URLs:

| File Name              | Wiki Page Name    | URL                       |
| ---------------------- | ----------------- | ------------------------- |
| `Home.md`              | Home              | `/wiki/Home`              |
| `Quick-Start-Guide.md` | Quick Start Guide | `/wiki/Quick-Start-Guide` |
| `Core-Concepts.md`     | Core Concepts     | `/wiki/Core-Concepts`     |
| `API-Reference.md`     | API Reference     | `/wiki/API-Reference`     |

**Rules:**

- Replace spaces with hyphens (`-`)
- Keep capitalization consistent
- Use `.md` extension for files, but omit when linking

---

## 🔗 Internal Linking

### In Wiki Files

Use double brackets:

```markdown
See [[Quick Start Guide]] for details.
Go to [[API Reference]] for endpoints.
```

### Linking to Source Code

Use full GitHub URLs:

```markdown
[View Source](https://github.com/your-org/repo/blob/main/path/to/file.ts)
```

### Linking to Issues

```markdown
[Issue #123](https://github.com/your-org/repo/issues/123)
```

---

## 🎨 Wiki Features

### Sidebar Navigation

The `_Sidebar.md` file creates a sidebar on every page. Update it to change navigation.

### Home Page

`Home.md` is the entry point. It should have:

- Quick navigation table
- Overview
- Quick start example
- Links to all major sections

### Search

GitHub Wiki has built-in search. Users can search all wiki content.

### History

Every wiki page has version history. Click "Page History" to see changes.

---

## 🔄 Keeping Wiki Updated

### Automated Updates

Create a GitHub Action to sync wiki from documentation:

```yaml
# .github/workflows/sync-wiki.yml
name: Sync Wiki

on:
  push:
    branches: [main]
    paths:
      - 'apps/feature-permissions/documentation/github-wiki/**'

jobs:
  sync:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Sync to Wiki
        run: |
          git clone https://github.com/${{ github.repository }}.wiki.git wiki
          cp apps/feature-permissions/documentation/github-wiki/*.md wiki/
          cd wiki
          git config user.name "GitHub Action"
          git config user.email "action@github.com"
          git add .
          git commit -m "Auto-sync from main branch" || exit 0
          git push
```

### Manual Updates

1. Edit markdown files in `github-wiki/` folder
2. Clone wiki: `git clone https://github.com/your-org/repo.wiki.git`
3. Copy updated files
4. Commit and push

---

## 📊 Wiki Structure

```
┌─────────────────────────────────────────┐
│              Home (Entry)                │
│  - Quick nav                             │
│  - Overview                              │
│  - Quick start                           │
└───────────┬─────────────────────────────┘
            │
     ┌──────┴───────┬──────────┬──────────┐
     │              │          │          │
┌────▼────┐  ┌─────▼─────┐ ┌──▼──┐  ┌────▼────┐
│ Getting │  │ Core      │ │Impl │  │Reference│
│ Started │  │ System    │ │     │  │         │
└────┬────┘  └─────┬─────┘ └──┬──┘  └────┬────┘
     │             │           │          │
  Quick Start   JWT Auth    Guides    API Ref
  Core Concepts RBAC Core   Frontend  Tokens
  Quick Ref     Dynamic UI  Backend   Use Cases
```

---

## 🎯 Best Practices

### 1. Keep Home Page Updated

The Home page is the first thing users see. Keep it:

- Concise and scannable
- With clear navigation
- Updated with latest features

### 2. Use Consistent Formatting

- **Bold** for emphasis
- `Code blocks` for commands
- > Blockquotes for tips
- Tables for structured data

### 3. Add Examples

Every concept should have a code example.

### 4. Link Liberally

Link to related pages, source code, and issues.

### 5. Update Sidebar

When adding new pages, update `_Sidebar.md`.

---

## 🔧 Customization

### Custom CSS

GitHub Wiki doesn't support custom CSS, but you can use:

- Emoji for visual cues
- Tables for layout
- Badges from shields.io

### Badges

```markdown
![Status](https://img.shields.io/badge/status-production--ready-brightgreen)
![Coverage](https://img.shields.io/badge/coverage-95%25-brightgreen)
```

### Diagrams

Use ASCII art or link to images:

```markdown
![Architecture Diagram](https://your-url/diagram.png)
```

---

## ✅ Wiki Launch Checklist

### Pre-Launch

- [ ] All markdown files created
- [ ] Internal links tested
- [ ] Code examples verified
- [ ] Sidebar navigation complete
- [ ] Home page polished

### Launch

- [ ] Clone wiki repository
- [ ] Copy all markdown files
- [ ] Commit and push
- [ ] Verify on GitHub
- [ ] Test all navigation links

### Post-Launch

- [ ] Announce to team (Slack, email)
- [ ] Add wiki link to repository README
- [ ] Set up automated sync (optional)
- [ ] Monitor for issues
- [ ] Gather feedback

---

## 📚 Page Priority

### High Priority (Create First)

1. **Home** - Entry point
2. **Quick Start Guide** - Get users started
3. **Core Concepts** - Foundation
4. **API Reference** - Most consulted
5. **Quick Reference** - Daily use

### Medium Priority

6. **JWT Authentication**
7. **Implementation Guide**
8. **Navigation Migration Guide**
9. **Troubleshooting**
10. **FAQ**

### Lower Priority (Can Add Later)

11-16. Remaining pages

---

## 🚀 Quick Commands

```bash
# Clone wiki
git clone https://github.com/your-org/repo.wiki.git

# Update wiki
cd repo.wiki
cp /path/to/github-wiki/*.md .
git add .
git commit -m "Update documentation"
git push

# View locally
# (GitHub Wiki doesn't support local preview, but you can use any markdown viewer)
```

---

## 🎉 You're Done!

Once you push the files, your wiki will be live at:

```
https://github.com/your-org/your-repo/wiki
```

Share it with your team and start collaborating!

---

**Happy Documenting! 📘✨**
