# CloudForge — DevSecOps & Cloud-Native Platform

![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=flat-square&logo=kubernetes&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-844FBA?style=flat-square&logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white)
![ArgoCD](https://img.shields.io/badge/ArgoCD-EF7B4D?style=flat-square&logo=argo&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=flat-square&logo=prometheus&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white)

## Overview

CloudForge is a cloud-native DevSecOps platform designed to demonstrate the complete software delivery lifecycle, from application development and infrastructure provisioning to secure CI/CD, GitOps, observability and reliability engineering.

The platform hosts a distributed task management application built with Go, Node.js and MySQL.

It implements production-oriented engineering practices in a local, cost-efficient environment without requiring paid cloud infrastructure.

## Key Features

- Microservices-based application architecture
- Automated container builds and registry publishing
- Kubernetes orchestration with declarative environment configurations
- GitOps continuous delivery with Argo CD
- Gateway API networking with Envoy Gateway and MetalLB
- Reusable Terraform infrastructure modules
- Prometheus application instrumentation
- Service Level Objectives and error-budget alerting
- Mandatory vulnerability and secret scanning
- Automated end-to-end integration tests
- Infrastructure drift detection and recovery

## Application Architecture

| Service | Technology | Responsibility |
|---|---|---|
| Auth Service | Go, Gin, JWT | Registration and authentication |
| Task Service | Node.js, Express | Task creation and retrieval |
| Notify Service | Go | Notification event processing |
| Database | MySQL | Persistent user storage |

## Technology Stack

| Domain | Technologies |
|---|---|
| Application | Go, Node.js, MySQL |
| Containers | Docker, Docker Compose |
| Orchestration | Kubernetes, Kind |
| Configuration | Kustomize |
| Infrastructure as Code | Terraform |
| CI/CD | GitHub Actions, GHCR |
| GitOps | Argo CD |
| Networking | Gateway API, Envoy Gateway, MetalLB |
| Observability | Prometheus, PromQL |
| Security | Trivy, Gitleaks |
| Reliability | SLOs, error budgets, alerting rules |

## CI/CD Pipeline

Application changes pass through an automated delivery pipeline:

1. Repository secret scanning
2. End-to-end integration smoke tests
3. Container image builds
4. Mandatory vulnerability scanning
5. Publishing scanned images to GHCR
6. Updating the GitOps repository
7. Argo CD synchronization

Container images are tagged using Git commit SHA identifiers to improve release traceability.

Image publishing and GitOps updates are restricted to successful main-branch pipelines.

## Infrastructure as Code

CloudForge supports two independent deployment approaches.

### Kubernetes and GitOps

- Kubernetes Deployments and StatefulSets
- Persistent volume claims
- Startup, readiness and liveness probes
- Resource requests and limits
- Development, staging and production Kustomize overlays
- Automated synchronization and self-healing

The development environment has been deployed and tested locally.

### Terraform and Docker

- Reusable database and microservice modules
- Isolated Docker networking
- Persistent database storage
- Configurable environment variables
- Explicit and implicit resource dependencies
- Infrastructure drift detection
- Automated Terraform validation in GitHub Actions

The standalone Terraform deployment allows the application to run without Kubernetes.

## DevSecOps

Security is integrated into the software delivery lifecycle.

- Gitleaks repository secret scanning
- Trivy HIGH and CRITICAL vulnerability scanning
- Mandatory security gates before image publishing
- Multi-stage Docker builds
- Non-root application containers
- Externalized credentials
- Automated integration smoke tests

During vulnerability remediation, the recorded baseline of 98 HIGH and CRITICAL findings was reduced to zero within the tested scan scope.

## Observability and Reliability

CloudForge includes custom Prometheus instrumentation across all three microservices.

Collected metrics include:

- HTTP request rates
- HTTP error rates
- Request duration histograms
- In-flight requests
- Authentication attempts
- Task creation events
- Notification processing outcomes

The monitoring configuration includes 19 recording and alerting rules, validated through 18 automated test scenarios.

Reliability engineering practices include:

- Service Level Indicators
- Service Level Objectives
- Error budgets
- Burn-rate alerting
- Incident investigation
- Resource optimization

## Engineering Challenges

The platform was developed on resource-constrained local hardware.

Significant engineering challenges included Kubernetes control-plane instability, CPU contention, monitoring overhead and container vulnerability remediation.

These challenges were addressed through resource optimization, lightweight monitoring, controlled workload scheduling and systematic troubleshooting.

## Repository Structure

    cloudforge/
    ├── .github/workflows/
    ├── infrastructure/
    │   ├── kind/
    │   ├── metallb/
    │   └── terraform/
    │       ├── environments/
    │       ├── examples/
    │       └── modules/
    ├── kubernetes/
    │   ├── base/
    │   └── overlays/
    │       ├── dev/
    │       ├── staging/
    │       └── prod/
    ├── gitops/
    ├── monitoring/
    ├── security/
    ├── scripts/
    └── docs/

## Project Results

| Achievement | Result |
|---|---|
| Application microservices | 3 |
| Deployment approaches | 2 |
| Kubernetes environment configurations | 3 |
| Prometheus recording and alerting rules | 19 |
| Automated monitoring test scenarios | 18 passed |
| Historical HIGH/CRITICAL vulnerability findings | 98 → 0 |
| Mandatory application CI/CD pipeline | Passed |
| Terraform validation pipeline | Passed |
| End-to-end application integration | Tested |

## Documentation

- [Observability and SRE](docs/observability.md)
- [Security and DevSecOps](docs/security.md)
- [System Architecture](docs/architecture.md)
- [Deployment and Quick-Start Guide](docs/deployment.md)
- [Incident Report — Kubernetes Resource Saturation](docs/incident-report-001.md)

## Application Repository

[CloudForge Microservices — Application Source Code](https://github.com/LeqaaBedair0/DokerDeploy)

## Current Limitations

CloudForge is a production-oriented learning and portfolio platform, not a production-hosted service.

- Infrastructure runs locally rather than on a public cloud.
- Task data is currently stored in memory.
- MySQL uses single-instance local persistent storage.
- Terraform state is stored locally.
- Monitoring runs on demand due to hardware constraints.
- Grafana deployment is deferred.
- Staging and production overlays are configured but have not been fully deployed and validated.
- Notification events are processed and logged rather than delivered through an external messaging provider.

## Author

**Leqaa Bedair**

DevOps & Cloud Engineering Portfolio Project

Focused on cloud-native infrastructure, automation, DevSecOps and Site Reliability Engineering.

[GitHub Profile](https://github.com/LeqaaBedair0)
