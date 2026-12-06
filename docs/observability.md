# CloudForge Observability and SRE

## Overview

CloudForge implements lightweight application monitoring
and Site Reliability Engineering practices using Prometheus.

The monitoring architecture is designed for a
resource-constrained local Kubernetes environment.

## Technology Stack

- Prometheus
- PromQL
- Promtool
- Kubernetes
- Kustomize
- GitHub Actions
- Go Prometheus Client
- Node.js prom-client

## Monitoring Architecture

```mermaid
flowchart LR
    A[Auth Service] -->|Metrics| P[Prometheus]
    T[Task Service] -->|Metrics| P
    N[Notify Service] -->|Metrics| P
    P --> R[Recording Rules]
    R --> S[SLO Indicators]
    R --> AL[Alerting Rules]
    G[GitHub Actions] --> V[Promtool Validation]
    V --> U[Unit Tests]
```

## Application Metrics

### Common HTTP Metrics

- http_requests_total
- http_request_duration_seconds
- http_requests_in_flight

### Auth Service

- authentication_attempts_total8

### Task Service

- tasks_created_total
- notification_requests_total

### Notify Service

- notifications_received_total
- notifications_processed_total

## Service Level Objectives

| Indicator | Target | Window |
|---|---|---|
| HTTP non-5xx ratio | 99.9% | 30 days |
| Requests within 500ms | 95% | 30 days |
| Notification request success | 99% | 30 days |

These are proposed reliability targets, not measured
production guarantees.

## Alerting Rules

| Alert | Severity |
|---|---|
| ServiceDown | Critical |
| HighHTTPErrorRate | Critical |
| HighRequestLatency | Warning |
| NotificationFailure | Warning |
| FastErrorBudgetBurn | Critical |
| SustainedErrorBudgetBurn | Warning |

## Error Budget

The HTTP reliability objective allows a 0.1% server
error ratio.

Burn Rate = Observed Error Ratio / Allowed Error Ratio

Burn rates above 1 indicate faster consumption
of the permitted error budget.

## Automated Validation

The monitoring configuration includes:

- 19 recording and alerting rules
- 18 automated unit test scenarios
- GitHub Actions validation workflow

Local validation:

```bash
cd monitoring/prometheus/standalone

promtool check rules rules.yaml
promtool test rules rules-test.yaml
```

## Local Resource Optimization

| Configuration | Value |
|---|---|
| Scrape interval | 180 seconds |
| Default evaluation interval | 180 seconds |
| Long-window rule evaluation | 15 minutes |
| Retention period | 2 hours |
| Retention size | 300 MB |
| Prometheus memory limit | 256 MiB |
| Prometheus CPU limit | 250m |
| GOMAXPROCS | 1 |

Monitoring workloads are disabled by default
to preserve local system resources.

## Known Limitations

- Prometheus uses ephemeral storage.
- Continuous 30-day monitoring is unavailable.
- Grafana dashboards are deferred.
- External alert delivery is not implemented.
- Monitoring operates on demand.
- HTTP non-5xx responses do not necessarily
  represent successful business operations.
- Notification processing does not guarantee
  actual notification delivery.

## Future Improvements

- Persistent Prometheus storage
- Grafana dashboards
- Alertmanager integration
- Continuous SLO measurement
- Distributed tracing
- Centralized logging
- Supported Prometheus version upgrades
