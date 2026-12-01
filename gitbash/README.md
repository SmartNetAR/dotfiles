# Git Bash Configuration for Windows

This directory contains Git Bash aliases and helper functions that are automatically loaded when you start Git Bash on Windows.

## Table of Contents
- [How Git Bash Loads Configuration](#how-git-bash-loads-configuration)
- [Setup Instructions](#setup-instructions)
- [What's Included](#whats-included)
- [Testing Your Setup](#testing-your-setup)
- [Troubleshooting](#troubleshooting)

## How Git Bash Loads Configuration

Git Bash for Windows loads shell configuration in this order:

1. **System-wide configuration**: `/etc/profile` and `/etc/bash.bashrc`
2. **Profile scripts**: All `.sh` files in `/etc/profile.d/` directory
   - This is where our `aliases.sh` gets loaded via symbolic link
3. **User configuration**: `~/.bash_profile`, `~/.bashrc`, or `~/.profile` (if they exist)

### Why Use `/etc/profile.d/`?

- Git Bash automatically sources all `.sh` files in this directory
- Works globally for all users on the system
- No need to modify `~/.bashrc` or `~/.bash_profile`
- Survives Git for Windows updates (the symlink remains intact)

## Setup Instructions

### One-Time Setup

1. **Open Command Prompt as Administrator**
   - Press `Win + X` and select "Command Prompt (Admin)" or "Windows Terminal (Admin)"

2. **Delete the default aliases file** (if it exists):
   ```powershell
   del "C:\Program Files\Git\etc\profile.d\aliases.sh"
   ```

3. **Create a symbolic link** to your dotfiles:
   ```powershell
   cmd /c mklink /d "C:\Program Files\Git\etc\profile.d\aliases.sh" "c:\projects\.dotfiles\gitbash\aliases.sh"
   ```

4. **Verify the symbolic link was created**:
   ```powershell
   dir "C:\Program Files\Git\etc\profile.d\" | findstr aliases.sh
   ```

   You should see something like:
   ```
   01/07/2024  10:30 AM    <SYMLINK>      aliases.sh [c:\projects\.dotfiles\gitbash\aliases.sh]
   ```

5. **Close and reopen Git Bash** to load the new configuration

## What's Included

### Git Helper Functions

The `aliases.sh` file includes helper functions that detect branch names automatically:

- **`git_current_branch()`** - Returns the current branch name
- **`git_main_branch()`** - Detects main branch (searches: main, master, trunk, mainline, default)
- **`git_develop_branch()`** - Detects development branch (searches: develop, development, dev, devel)

These functions check:
1. Local branches (`refs/heads/`)
2. Remote branches in origin (`refs/remotes/origin/`)
3. Remote branches in upstream (`refs/remotes/upstream/`)

### Smart Branch-Switching Aliases

These aliases automatically detect the correct branch name in any project:

```bash
gswd    # Switch to development branch (automatically detects develop/dev/development)
gswm    # Switch to main branch (automatically detects main/master/trunk)
gcd     # Checkout development branch
gcm     # Checkout main branch
```

### Private Branch Aliases (`gswx` / `gswy` / `gswz`)

These switch to project-specific branches whose names are **not** stored in this
repository. The names come from environment variables defined in
`~/.gitbash_local.sh`, which `aliases.sh` sources at startup if it exists:

```bash
cp gitbash/local.sh.example ~/.gitbash_local.sh
# then edit ~/.gitbash_local.sh and set GIT_BRANCH_X / _Y / _Z
```

```bash
gswx    # git switch "$GIT_BRANCH_X"
gswy    # git switch "$GIT_BRANCH_Y"
gswz    # git switch "$GIT_BRANCH_Z"
```

If a variable is not set, the alias prints a hint instead of failing silently.
Use the same file for anything else that shouldn't be public.

### Full Git Aliases Collection

Over 150+ git aliases inspired by Oh My Zsh, including:

**Branching & Switching:**
- `gb` - git branch
- `gba` - git branch --all
- `gbd` - git branch --delete
- `gsw` - git switch
- `gswc` - git switch --create
- `gco` - git checkout
- `gcb` - git checkout -b

**Committing:**
- `gc` - git commit --verbose
- `gca` - git commit --verbose --all
- `gcam` - git commit --all --message
- `gcmsg` - git commit --message

**Status & Diff:**
- `gst` - git status
- `gsb` - git status --short --branch
- `gss` - git status --short
- `gd` - git diff
- `gdca` - git diff --cached

**Fetching & Pulling:**
- `gf` - git fetch
- `gfa` - git fetch --all --prune
- `gl` - git pull
- `gpr` - git pull --rebase

**Pushing:**
- `gp` - git push
- `gpf` - git push --force-with-lease
- `gpsup` - git push --set-upstream origin

**Logging:**
- `glog` - git log --oneline --decorate --graph
- `gloga` - git log --oneline --decorate --graph --all
- `glol` - git log --graph --pretty (with colors)

**Rebasing:**
- `grb` - git rebase
- `grbd` - git rebase develop (auto-detects)
- `grbm` - git rebase main (auto-detects)
- `grbi` - git rebase --interactive

**Stashing:**
- `gsta` - git stash push
- `gstp` - git stash pop
- `gstl` - git stash list
- `gstaa` - git stash apply

### GitHub PR Comment Viewers

Special aliases for viewing GitHub PR comments via `gh` CLI:

```bash
ghprc 123        # View all comments on PR #123
ghprcu 123       # View only unresolved comments on PR #123
ghprcr 123       # View only resolved comments on PR #123
ghprcu-auto      # Auto-detect PR number from current branch and show unresolved comments
```

**Requirements:**
- Install [GitHub CLI](https://cli.github.com/)
- Set `GH_PR_OWNER` and `GH_PR_REPO` in `~/.gitbash_local.sh` (see the
  [private branch aliases](#private-branch-aliases-gswx--gswy--gswz) section).
  The repository these aliases query is not stored in this repo; if the
  variables are missing, the alias prints a hint instead of failing silently.

## Testing Your Setup

### 1. Verify the Symbolic Link

Open Git Bash and run:
```bash
ls -la "/c/Program Files/Git/etc/profile.d/aliases.sh"
```

Expected output:
```
lrwxrwxrwx 1 User 197609 39 Jan  7 10:30 /c/Program Files/Git/etc/profile.d/aliases.sh -> c:/projects/.dotfiles/gitbash/aliases.sh
```

### 2. Verify Functions are Loaded

```bash
type git_develop_branch
type git_main_branch
```

Expected output:
```
git_develop_branch is a function
git_main_branch is a function
```

### 3. Test Branch Detection

```bash
# In any git repository
git_main_branch      # Should output: main or master
git_develop_branch   # Should output: develop or dev
```

### 4. Test Aliases

```bash
# Test a simple alias
alias gswd

# Expected output:
# alias gswd='git switch $(git_develop_branch)'

# Test the alias (will switch to develop branch)
gswd
```

## Troubleshooting

### Aliases Not Working in VS Code Terminal

**Problem:** Aliases work in Git Bash but not in VS Code's integrated terminal.

**Solution:** VS Code uses its own bash session. Make sure you're using Git Bash as your default terminal:

1. In VS Code, press `Ctrl + Shift + P`
2. Search for "Terminal: Select Default Profile"
3. Select "Git Bash"
4. Close and reopen the terminal

### Symbolic Link Not Created

**Problem:** `mklink` command fails with "Access denied" or "You do not have sufficient privilege"

**Solution:**
- Make sure you're running Command Prompt as Administrator
- Try using PowerShell as Administrator instead:
  ```powershell
  New-Item -ItemType SymbolicLink -Path "C:\Program Files\Git\etc\profile.d\aliases.sh" -Target "c:\projects\.dotfiles\gitbash\aliases.sh"
  ```

### Functions Return "command not found"

**Problem:** Running `git_develop_branch` returns "command not found"

**Solution:**
1. Verify the symbolic link exists (see Testing section)
2. Manually source the file to test:
   ```bash
   source "/c/Program Files/Git/etc/profile.d/aliases.sh"
   type git_develop_branch
   ```
3. If it works after sourcing, restart Git Bash to load automatically

### Wrong Branch Detected

**Problem:** `git_develop_branch` returns the wrong branch name

**Solution:** The function searches in this order:
1. Local branches: develop, development, dev, devel
2. Remote origin: develop, development, dev, devel
3. Remote upstream: develop, development, dev, devel

If multiple branches match, it returns the first match. Check your branches:
```bash
git branch -a | grep -E "(develop|dev)"
```

### Changes Not Reflecting After Editing aliases.sh

**Problem:** You edited `aliases.sh` but changes don't appear in Git Bash

**Solution:**
1. Close and reopen Git Bash (new sessions load the file)
2. OR manually reload in current session:
   ```bash
   source "/c/Program Files/Git/etc/profile.d/aliases.sh"
   ```

## Making Changes

When you want to add or modify aliases:

1. **Edit the file**: `c:\projects\.dotfiles\gitbash\aliases.sh`
2. **Test your changes**:
   ```bash
   source "/c/Program Files/Git/etc/profile.d/aliases.sh"
   ```
3. **Commit to git**: Changes are automatically synced via dotfiles repo
4. **New sessions**: All new Git Bash windows will use the updated aliases

## Related Files

- **Main aliases file**: `c:\projects\.dotfiles\gitbash\aliases.sh`
- **Symbolic link**: `C:\Program Files\Git\etc\profile.d\aliases.sh`
- **Git Bash installation**: `C:\Program Files\Git\`

## Additional Resources

- [Git Bash Documentation](https://git-scm.com/docs/git-bash)
- [Oh My Zsh Git Plugin](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git) (inspiration for these aliases)
- [GitHub CLI Documentation](https://cli.github.com/manual/)
