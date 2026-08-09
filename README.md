# RPM Build → GHCR → Jenkins Test Pipeline

## Poora Flow

```
GitHub Repo (push to main)
        │
        ▼
┌─────────────────────────────┐
│   GitHub Actions            │
│   rpm-build-push.yml        │
│                             │
│  1. Source checkout         │
│  2. RPM build (rpmbuild)    │
│  3. RPM → Docker image pack │
│  4. GHCR push               │
│     :latest (replace hota)  │
│     :1.0-1  (version tag)   │
└─────────────────────────────┘
        │
        ▼
  ghcr.io/<user>/<repo>:latest
        │
        ▼
┌─────────────────────────────┐
│   Jenkins Pipeline          │
│   Jenkinsfile-rpm-test      │
│                             │
│  1. GHCR se image pull      │
│  2. RPM extract             │
│     (docker create + cp)    │
│  3. RPM verify              │
│  4. RPM install + test      │
│  5. Docker container test   │
│  6. Test report publish     │
└─────────────────────────────┘
        │
        ▼
  Test Results (PASS/FAIL)
  Artifact: test-results.txt
```

---

## Files ka Structure

```
project/
├── .github/
│   └── workflows/
│       └── rpm-build-push.yml    ← GitHub Actions workflow
├── packaging/
│   └── myapp.spec                ← RPM spec file
├── scripts/
│   └── myapp.sh                  ← App script (RPM mein jayega)
├── config/
│   └── myapp.conf                ← Config file (RPM mein jayega)
├── Jenkinsfile-rpm-test          ← Jenkins test pipeline
└── README.md
```

---

## Step 1: GitHub Repository Setup

### 1.1 Repository visibility
- GitHub repo ko **public** rakho YA
- GHCR ke liye package visibility **public** karo

### 1.2 GitHub Actions permissions
- Repo Settings → Actions → General
- **Workflow permissions** → `Read and write permissions` ✅

---

## Step 2: Spec File customize karo

`packaging/myapp.spec` mein apni values bharo:

```spec
Name:     myapp          # ← apna app name
Version:  1.0            # ← version
Release:  1%{?dist}
```

---

## Step 3: GitHub Actions Trigger

`main` branch pe koi bhi push karo — workflow automatically chalega:

```bash
git add .
git commit -m "trigger build"
git push origin main
```

GitHub → Actions tab mein progress dekho.

Build complete hone ke baad GHCR pe image milegi:
```
ghcr.io/<username>/<repo>:latest
ghcr.io/<username>/<repo>:1.0-1
```

---

## Step 4: Jenkins Setup

### 4.1 Jenkins Credentials banao

Jenkins → Manage Jenkins → Credentials → Add:

| Credential ID  | Type        | Value                              |
|---------------|-------------|-------------------------------------|
| `GITHUB_USER`  | Secret text | Tumhara GitHub username             |
| `GITHUB_TOKEN` | Secret text | GitHub PAT (`read:packages` scope)  |

### 4.2 Jenkinsfile-rpm-test mein values bharo

```groovy
GITHUB_REPO = "anup/myapp"    // ← tumhara GitHub username/repo
RPM_NAME    = "myapp"         // ← tumhara RPM name
```

### 4.3 Jenkins Job banao

1. New Item → Pipeline → Name: `RPM-Test`
2. Pipeline → Definition: `Pipeline script from SCM`
3. SCM: Git, repo URL, branch: `main`
4. Script Path: `Jenkinsfile-rpm-test`
5. Save → Build Now

---

## Step 5: Jenkins Pipeline Stages

| Stage | Kaam |
|-------|------|
| Prepare | Working directories banao |
| Login to GHCR | Docker login GHCR pe |
| Pull Image | `docker pull ghcr.io/.../myapp:latest` |
| Extract RPM | `docker create` + `docker cp /rpm/` |
| Verify RPM | `rpm -qip` se metadata check |
| Install & Test | `rpm -ivh` + binary run test |
| Docker Container Test | UBI9 container mein clean install test |
| Publish Report | PASS/FAIL count + artifact save |
| Cleanup | Docker images aur temp files delete |

---

## Test Report Example

```
RPM Test Report
===============
Date: Sun Aug 09 2026
Build: 5

--- TEST 1: RPM file exists ---
PASS: RPM file exist karti hai

--- TEST 2: RPM validity check ---
PASS: RPM valid hai

--- TEST 3: RPM metadata ---
Name        : myapp
Version     : 1.0
Release     : 1
Architecture: noarch

--- TEST 4: RPM file list ---
/usr/local/bin/myapp
/etc/myapp/myapp.conf
/var/log/myapp

--- TEST 5: RPM Installation ---
PASS: RPM install hua

--- TEST 9: Docker Container Test ---
PASS: Container mein RPM install hua

Results: ✅ PASS=6  ❌ FAIL=0  ⚠️  WARN=0
```

---

## Important Notes

- GitHub Actions mein `GITHUB_TOKEN` automatically available hota hai — koi extra secret nahi chahiye
- Jenkins mein `GITHUB_TOKEN` ko `read:packages` scope chahiye GHCR se pull ke liye
- RPM build ke liye `rpmbuild` tool Jenkins agent pe hona chahiye ya Docker agent use karo
- `redhat/ubi9-minimal` image test stage mein use hoti hai — internet access chahiye
