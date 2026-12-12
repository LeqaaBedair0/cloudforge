# Incident Report — INC-001

## Kubernetes Control Plane Instability and Resource Saturation

| Field | Details |
|---|---|
| Incident ID | INC-001 |
| Incident period | December 5–9, 2026 |
| Severity | SEV-2 — Major local infrastructure disruption |
| Environment | Kubernetes development cluster |
| Status | Resolved through mitigation |
| Author | Leqaa Bedair |

## 1. Executive Summary

The CloudForge Kubernetes cluster experienced significant instability during the implementation of its observability infrastructure.

The incident resulted in Kubernetes API timeouts, repeated control-plane component restarts and degraded workload availability.

Investigation identified severe CPU contention on resource-constrained local infrastructure. Recovery was achieved by reducing concurrent workloads, isolating the worker node, disabling non-essential components and adopting a lightweight monitoring architecture.

## 2. Infrastructure Environment

- Intel Celeron N4020 processor
- 2 CPU cores and 2 threads
- 8 GB host RAM
- Windows 11 with WSL2
- Docker Engine
- Two-node Kind Kubernetes cluster
- Argo CD
- Envoy Gateway
- MetalLB
- Prometheus monitoring

## 3. Incident Symptoms

- Kubernetes API TLS handshake timeouts
- Slow or unresponsive kubectl commands
- Repeated control-plane container restarts
- High CPU pressure
- Excessive system load
- Grafana startup difficulties
- Slow etcd request processing
- Degraded infrastructure responsiveness

## 4. Investigation and Evidence

The following tools were used during the investigation:

| Tool | Purpose |
|---|---|
| docker stats | Container resource consumption |
| top | Process-level resource investigation |
| uptime | System load analysis |
| /proc/pressure/cpu | CPU contention measurement |
| /proc/pressure/io | I/O pressure measurement |
| free -h | Memory availability |
| kubectl get pods | Workload health and restart counts |
| Kubernetes readyz endpoint | API server readiness |
| kubectl logs | Component-level diagnostics |

### Recorded Observations

| Metric | Observed value |
|---|---|
| CPU pressure, avg60 | Up to 98.19% |
| System load average | Up to 50 during investigation |
| Runnable processes | Up to 91 |
| CPU idle | Approximately 0–1% during saturation |
| I/O pressure, avg60 | 21.16% during one diagnostic snapshot |
| etcd request latency | Some requests exceeded one second |

These observations indicated severe resource contention affecting the Kubernetes control plane.

## 5. Root Cause Analysis

The primary identified contributing factor was CPU saturation caused by concurrent infrastructure workloads exceeding the practical capacity of the host machine.

Contributing factors included:

- Monitoring stack resource consumption
- Multiple Kubernetes infrastructure controllers
- Limited CPU capacity
- Concurrent Docker workloads
- Previously created containers restarting automatically after a system reboot

The exact contribution of each component was not independently isolated.

Grafana startup failures and I/O pressure were also observed, but their underlying causes were not conclusively established.

## 6. Recovery Actions

The following actions were performed:

1. Temporarily stopped the Kubernetes worker node to reduce resource contention.
2. Restored Kubernetes API responsiveness.
3. Removed the heavyweight kube-prometheus-stack deployment.
4. Disabled non-essential Argo CD components.
5. Scaled down monitoring workloads.
6. Temporarily disabled Envoy Gateway and MetalLB workloads.
7. Stopped unused Docker containers and the secondary monitoring cluster.
8. Disabled automatic restart policies for unused infrastructure containers.
9. Restarted the CloudForge worker node.
10. Verified application readiness, GitOps synchronization and database integrity.

## 7. Recovery Validation

Following mitigation:

- Kubernetes API readiness checks passed.
- Both Kubernetes nodes returned to Ready status.
- Application workloads returned to Running and Ready status.
- Argo CD reported Synced and Healthy.
- The original MySQL persistent volume remained bound.
- Existing database user records were successfully retrieved.
- No additional pod restarts were observed during a five-minute validation window.

CPU pressure decreased substantially from its peak, reaching approximately 19.69% during one recovery observation.

The validation confirmed short-term operational recovery, rather than guaranteed long-term stability.

## 8. Engineering Decisions

### Lightweight Monitoring

The full monitoring stack was replaced with a standalone Prometheus deployment.

The optimized configuration included:

- 180-second scrape interval
- 180-second evaluation interval
- GOMAXPROCS limited to one
- Two-hour metric retention
- 300 MB retention size
- CPU limit of 250 millicores
- Memory limit of 256 MiB

### On-Demand Infrastructure

Monitoring and optional networking components can be enabled when required instead of continuously consuming resources.

### Alternative Deployment Architecture

A standalone Terraform and Docker deployment was implemented as an alternative to Kubernetes.

This allows application demonstrations without running the Kubernetes control plane or its supporting controllers.

### Data Preservation

Recovery procedures prioritized preserving the existing MySQL persistent volume and database records rather than deleting and recreating the cluster.

## 9. Preventive Actions

| Action | Status |
|---|---|
| Replace heavyweight monitoring stack | Completed |
| Configure resource requests and limits | Completed |
| Disable unused container auto-start | Completed |
| Introduce on-demand monitoring | Completed |
| Implement alternative Terraform deployment | Completed |
| Document recovery procedures | Completed |
| Establish continuous long-term monitoring | Deferred |
| Deploy Grafana successfully | Deferred |
| Introduce production-grade high availability | Future improvement |

## 10. Lessons Learned

- Infrastructure complexity must be aligned with available resources.
- CPU pressure provides useful diagnostic information beyond CPU utilization alone.
- Kubernetes API failures may originate from underlying host resource contention.
- Data preservation should remain a priority during infrastructure recovery.
- Optional infrastructure components should be introduced incrementally.
- Successful deployment does not guarantee operational stability.
- Engineering trade-offs should be documented transparently.

## 11. Conclusion

The incident demonstrated the importance of capacity planning, systematic troubleshooting, resource optimization and controlled infrastructure recovery.

CloudForge recovered from significant infrastructure instability while preserving persistent database data.

The resulting architecture prioritizes reproducibility, operational simplicity and resource efficiency within the limitations of a local engineering environment.
