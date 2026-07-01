# Felei EmergencyNet — GitHub Deployment Guide

## How to Upload This Project to GitHub (Step-by-Step)

> **Skill Level:** Beginner. If you've never used GitHub, start at Step 1.
> If you already have a GitHub account and Git installed, skip to [Step 3](#step-3--create-a-new-repository-on-github).

---

## Step 1 — Create a Free GitHub Account

1. Open your browser and go to **https://github.com**
2. Click **"Sign up"**
3. Enter your email, create a password, and choose a username
4. Complete the verification and click **"Create account"**
5. Verify your email address by clicking the link GitHub sends you

---

## Step 2 — Install Git on Your Computer

Git is the tool that uploads your files to GitHub.

### On Windows:
1. Go to **https://git-scm.com/download/win**
2. Download the installer and run it
3. **During installation**, accept all defaults — just keep clicking **Next → Next → Install**
4. When finished, open **PowerShell** or **Command Prompt** and type:
   ```
   git --version
   ```
   You should see something like `git version 2.45.0`. If so, Git is installed.

### On Mac:
1. Open **Terminal**
2. Type `git --version` and press Enter
3. If not installed, macOS will prompt you to install it — follow the prompts

### On Linux:
```bash
sudo apt update && sudo apt install -y git
```

---

## Step 3 — Create a New Repository on GitHub

1. Log in to **https://github.com**
2. Click the **"+"** button in the top right corner → **"New repository"**
3. Fill in the form:

| Field | What to Enter |
|---|---|
| Repository name | `felei-emergencynet` |
| Description | `Portable offline emergency communications hub powered by Raspberry Pi` |
| Visibility | **Public** (so anyone can access it — this is open source!) |
| Initialize with README | ❌ **Leave unchecked** (we already have one) |
| Add .gitignore | ❌ **Leave unchecked** (we'll add our own) |
| Choose a license | ❌ **Leave unchecked** (we'll add our own) |

4. Click **"Create repository"**
5. You'll see a page with setup instructions — **keep this page open**, you'll need the URL shown (it looks like `https://github.com/YOUR-USERNAME/felei-emergencynet.git`)

---

## Step 4 — Prepare Your Project Files

Before uploading, we need to make sure the project has two important files: a `.gitignore` (tells Git which files to skip) and a `LICENSE`.

### 4.1 — The `.gitignore` File

This file is already created for you at the root of the project. It tells Git to skip temporary files, caches, and system files that don't belong in the repository.

### 4.2 — The `LICENSE` File

This file is already created for you. It uses the **MIT License**, which means anyone can freely use, modify, and distribute the project.

---

## Step 5 — Upload to GitHub (First Time)

Open **PowerShell** (Windows) or **Terminal** (Mac/Linux), then type these commands **one at a time**:

### 5.1 — Navigate to the project folder
```powershell
cd C:\Users\sawilliams\.gemini\antigravity\scratch\felei_emergencynet
```

### 5.2 — Initialize Git
```powershell
git init
```
> This tells Git to start tracking this folder. You only do this once.

### 5.3 — Add all files
```powershell
git add .
```
> This stages every file in the project for upload. The `.gitignore` file will automatically exclude the files that shouldn't be uploaded.

### 5.4 — Create your first commit
```powershell
git commit -m "Initial release: Felei EmergencyNet v1.0 — complete platform with field guide"
```
> A "commit" is like saving a snapshot of your project with a label.

### 5.5 — Connect to GitHub
Replace `YOUR-USERNAME` with your actual GitHub username:
```powershell
git remote add origin https://github.com/YOUR-USERNAME/felei-emergencynet.git
```

### 5.6 — Set the default branch
```powershell
git branch -M main
```

### 5.7 — Push (upload) to GitHub
```powershell
git push -u origin main
```

> **First-time login:** GitHub will ask you to authenticate.
> - A browser window may open asking you to authorize Git — click **"Authorize"**
> - Or it may ask for a **Personal Access Token** (see Step 6 below)

### ✅ Done! 

Refresh your GitHub repository page in your browser. You should see all your files.

---

## Step 6 — GitHub Authentication (If Asked for a Token)

GitHub no longer accepts passwords for Git operations. If prompted for credentials:

1. Go to **https://github.com/settings/tokens**
2. Click **"Generate new token"** → **"Generate new token (classic)"**
3. Fill in:
   - **Note:** `felei-emergencynet`
   - **Expiration:** 90 days (or "No expiration" for personal use)
   - **Scopes:** ✅ Check **`repo`** (full control of private repositories)
4. Click **"Generate token"**
5. **Copy the token immediately** (you won't see it again!)
6. When Git asks for your password, **paste the token** instead of your password

---

## What Gets Uploaded — File Map

Here's exactly what goes to GitHub and what each folder/file does:

```
felei-emergencynet/
│
├── 📄 README.md                          ← Project overview (shows on GitHub homepage)
├── 📄 LICENSE                            ← MIT open source license
├── 📄 .gitignore                         ← Files to exclude from Git
│
├── 📁 docs/                              ← All documentation
│   ├── 📁 images/                        ← Visual assets
│   │   ├── 🖼️ logo_icon.jpg              ← Project branding logo
│   │   ├── 🖼️ hardware_kit.jpg           ← Hardware parts flat-lay photo
│   │   └── 🖼️ assembled_unit.jpg         ← Completed node photo
│   ├── 📁 manuals/                       ← Technical & field manuals
│   │   ├── 📄 hardware_manual_vol1.md    ← Vol 1: Hardware & power engineering
│   │   ├── 📄 server_manual_vol2.md      ← Vol 2: OS & server configuration
│   │   ├── 📄 deployment_manual_vol4.md  ← Vol 4: Field operations
│   │   └── 📄 firefighter_field_guide.md ← 🔥 Step-by-step build guide
│   └── 📄 pitch_deck.md                  ← Humanitarian pitch slides
│
├── 📁 scripts/                           ← Setup & automation scripts
│   ├── 📄 setup_pi.sh                    ← Master setup (OS hardening + packages)
│   ├── 📄 setup_ap.sh                    ← Wi-Fi access point configuration
│   ├── 📄 setup_mesh.sh                  ← batman-adv mesh networking
│   ├── 📄 download_models.sh             ← AI model preloader
│   ├── 📄 monitor_ups.py                 ← Battery telemetry daemon
│   ├── 📄 bootstrap_workspace.py         ← Directory structure scaffolding
│   └── 📁 templates/                     ← Config file templates
│       ├── 📄 dhcpcd.conf.template
│       ├── 📄 dnsmasq.conf.template
│       ├── 📄 hostapd.conf.template
│       ├── 📄 sshd_config.template
│       └── 📄 felei-ups.service
│
├── 📁 software/
│   └── 📁 server/
│       ├── 📁 docker/                    ← Container orchestration
│       │   ├── 📄 docker-compose.yml     ← All services definition
│       │   ├── 📄 nginx.conf             ← Reverse proxy config
│       │   └── 📄 element_config.json    ← Chat client settings
│       ├── 📁 matrix/
│       │   └── 📄 homeserver.yaml.template ← Chat server config
│       ├── 📁 voice/
│       │   └── 📄 murmur.ini             ← Voice server config
│       └── 📁 web/                       ← Dashboard portal
│           ├── 📄 index.html
│           ├── 📄 style.css
│           └── 📄 app.js
│
├── 📁 hardware/                          ← (Future: CAD files, PCB designs)
│   ├── 📁 cad/
│   └── 📁 pcb/
│
├── 📁 deployment/                        ← (Future: Ansible playbooks)
├── 📁 map_tiles/                         ← (Offline map tiles go here)
├── 📁 shared_files/                      ← (Shared documents for survivors)
├── 📁 tests/                             ← (Future: test suites)
└── 📁 training/                          ← (Future: training materials)
```

---

## Step 7 — Making Future Updates

After the initial upload, whenever you make changes:

```powershell
# Navigate to the project
cd C:\Users\sawilliams\.gemini\antigravity\scratch\felei_emergencynet

# Check what changed
git status

# Stage all changes
git add .

# Commit with a message describing what changed
git commit -m "Updated field guide with solar panel instructions"

# Push to GitHub
git push
```

That's it — three commands: `add`, `commit`, `push`.

---

## Step 8 — Making Your Repository Look Professional

After uploading, improve your GitHub page:

### 8.1 — Add Topics (Tags)
1. On your repository page, click the ⚙️ gear icon next to **"About"**
2. Add topics: `emergency`, `disaster-relief`, `raspberry-pi`, `offline`, `mesh-network`, `communications`, `open-source`, `humanitarian`
3. Add a website URL if you have one
4. Click **Save**

### 8.2 — Create a Release
1. On your repo page, click **"Releases"** (right sidebar)
2. Click **"Create a new release"**
3. Fill in:
   - **Tag:** `v1.0.0`
   - **Title:** `Felei EmergencyNet v1.0 — Initial Release`
   - **Description:** Copy the first paragraph from your README
4. Click **"Publish release"**

### 8.3 — Enable GitHub Pages (Optional — Free Website)
If you want the Firefighter Field Guide to be readable as a website:
1. Go to **Settings** → **Pages**
2. Under "Source", select **Deploy from a branch**
3. Branch: `main`, Folder: `/ (root)`
4. Click **Save**
5. Your docs will be available at `https://YOUR-USERNAME.github.io/felei-emergencynet/`

---

## Quick Command Cheat Sheet

| What You Want to Do | Command |
|---|---|
| First-time setup | `git init` |
| Stage files | `git add .` |
| Save a snapshot | `git commit -m "message"` |
| Upload to GitHub | `git push` |
| Download latest from GitHub | `git pull` |
| Check what changed | `git status` |
| View upload history | `git log --oneline -10` |
| Connect to GitHub repo | `git remote add origin https://github.com/USER/REPO.git` |
