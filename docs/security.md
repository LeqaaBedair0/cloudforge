# CloudForge Security Architecture

## 1. Security Objectives

CloudForge integrates automated security controls into its software delivery lifecycle to reduce credential exposure, vulnerable dependencies, and insecure container images.

## 2. Secret Scanning

**Tool:** Gitleaks v8.24.3

**Protected repositories:**
- DokerDeploy — application source code
- cloudforge — infrastructure and GitOps configuration

### Workflow Triggers

- Pushes to the main branch
- Pushes to security branches
- Pull requests targeting main
- Manual workflow execution

### Security Controls

- Git history scanning
- Read-only repository mounts
- Redacted secret detection logs
- Minimal GitHub Actions permissions
- Disabled persistent checkout credentials
- Non-zero exit codes when secrets are detected

### Security Control Validation

| Test | Application | Infrastructure |
|---|---|---|
| Baseline Git history scan | Passed | Passed |
| Synthetic secret detection | Passed | Passed |
| Clean content validation | Passed | Passed |

Synthetic credentials are generated temporarily inside GitHub Actions runners and are never committed to repository history.

A dedicated exit code of 42 distinguishes expected synthetic secret detection from ordinary execution failures.

## 3. Container Vulnerability Scanning

**Tool:** Trivy

Container images are scanned for HIGH and CRITICAL vulnerabilities.

Initial remediation results:

| Service | Baseline findings | Post-remediation findings |
|---|---:|---:|
| Auth | 25 | 0 |
| Task | 73 | 0 |
| Notify | 0 | 0 |
| Total | 98 | 0 |

These results represent findings reported during the remediation scans, not a permanent guarantee that the images are vulnerability-free.

## 4. Container Hardening

- Non-root runtime users
- Multi-stage Docker builds
- Minimal Alpine runtime images for Auth and Task
- Dependency updates
- Exclusion of unnecessary build files

## 5. Integration Testing

Automated smoke tests validate authentication, JWT authorization, task creation, notification processing, database connectivity, and metrics endpoints.

## 6. Current Limitations

- Vulnerability scanning is currently report-only.
- Security workflows are not yet mandatory dependencies of image publishing.
- Secret scanning does not guarantee detection of every credential.
- Kubernetes Secrets are provisioned manually.
- Automated secret rotation is not implemented.

## 7. Planned Improvements

- Mandatory CI/CD security gates
- Kubernetes manifest security scanning
- Infrastructure-as-code security scanning
- Software Bill of Materials generation
- Image signing and verification


## Mandatory Security Gates

The application CI/CD pipeline enforces mandatory security and integration checks before publishing container images.

The pipeline requires successful Gitleaks scanning and integration smoke tests before building release images.

Each built image is scanned using Trivy with HIGH and CRITICAL severity filtering and a non-zero exit code when matching vulnerabilities are detected.

Only successfully scanned images are published to GHCR. GitOps image updates depend on successful image publishing.

A controlled failure test verified that a failed security gate prevents downstream build jobs from executing.

The complete main-branch pipeline subsequently passed, including image publishing and GitOps repository updates.

The original report-only scanning workflow remains available for manual security audits.
