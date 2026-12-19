# stefanasemota | Global Configuration Hub

This repository acts as the Global Configuration Hub for the entire organization.

## 🚀 Key Roles

### 1. Global README
The `profile/README.md` inside this repo becomes the homepage for the entire organization. It is the perfect place for our **Skill Dashboard** and company-wide Agile guidelines.

### 2. Default Templates
Any issue or pull request templates defined here serve as the default for all other repositories in the organization that do not have their own localized templates.

### 3. Governance Code
This repository stores our **Symphony Governance** standards and reusable workflows, including:
- **Linting & Standard Checks** (`.github/workflows/standard-check.yml`): Automated verification of semantic commits and GPG/SSH signing.
- **CVE & Vulnerability Scanning** (`.github/workflows/cve-scan.yml`): Reusable Trivy filesystem scanner for CVEs and leaked secrets across Node.js, Python, Swift, and IaC lockfiles.
- **Semantic Release Workflows**: Standardized versioning and automated changelog generation.
- **Organization-wide Hook Scripts**: Shared configuration for local development consistency.

### 4. Calling the Reusable CVE Scan from Any Repository

> **Note for Personal Accounts:** This repository (`stefanasemota/.github`) must be **public** for other repositories on a personal GitHub account to call its reusable workflows.

Add `.github/workflows/cve-check.yml` to any project:

```yaml
name: CVE Check

on:
  pull_request:
  push:
    branches: [main]
  schedule:
    - cron: "0 6 * * 1" # Weekly Monday 06:00 UTC
  workflow_dispatch:

jobs:
  cve-scan:
    uses: stefanasemota/.github/.github/workflows/cve-scan.yml@main
    with:
      severity: "CRITICAL,HIGH"
      ignore-unfixed: true
      fail-on-findings: true
      upload-sarif: false # Set to true on public repos
```

---
*Maintained by stefanasemota Governance.*
