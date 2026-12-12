# CloudForge Architecture

## 1. Platform Architecture

```mermaid
flowchart TD
    DEV[Developer] --> SRC[Application Repository]
    SRC --> CI[GitHub Actions]

    CI --> SEC[Gitleaks Secret Scan]
    CI --> TEST[Integration Smoke Tests]

    SEC --> BUILD[Docker Image Build]
    TEST --> BUILD
    BUILD --> SCAN[Trivy Vulnerability Scan]
    SCAN --> GHCR[GitHub Container Registry]

    GHCR --> UPDATE[GitOps Image Tag Update]
    UPDATE --> INFRA[CloudForge Infrastructure Repository]

    INFRA --> ARGO[Argo CD]
    ARGO --> K8S[Kubernetes Cluster]

    INFRA --> TF[Terraform]
    GHCR --> TF
    TF --> DOCKER[Standalone Docker Environment]

    K8S --> APP1[CloudForge Application]
    DOCKER --> APP2[CloudForge Application]

    APP1 --> PROM[Prometheus]
    PROM --> SRE[SLOs and Alerting Rules]

    classDef security fill:#dc2626,color:white,stroke:#991b1b
    classDef infrastructure fill:#2563eb,color:white,stroke:#1d4ed8
    classDef automation fill:#7c3aed,color:white,stroke:#6d28d9
    classDef monitoring fill:#ea580c,color:white,stroke:#c2410c

    class SEC,SCAN security
    class K8S,DOCKER,TF infrastructure
    class CI,ARGO,UPDATE automation
    class PROM,SRE monitoring
```



## 2. Kubernetes Architecture

```mermaid
flowchart TD
    CLIENT[API Client] --> LB[MetalLB]
    LB --> ENVOY[Envoy Gateway]
    ENVOY --> ROUTE[HTTPRoute]

    subgraph DEV[Development Namespace]
        ROUTE -->|/login and /register| AS[Auth Service]
        ROUTE -->|/tasks| TS[Task Service]

        AS --> AP[Auth Deployment]
        TS --> TP[Task Deployment]

        AP --> DB[MySQL Service]
        DB --> MYSQL[MySQL StatefulSet]
        MYSQL --> PVC[Persistent Volume Claim]

        TP --> NS[Notify Service]
        NS --> NP[Notify Deployment]

        SECRET[App Secrets] -.-> AP
        SECRET -.-> TP
        SECRET -.-> MYSQL

        CONFIG[ConfigMap] -.-> AP
        CONFIG -.-> TP
    end

    subgraph GITOPS[Argo CD Namespace]
        ARGO[Application Controller]
    end

    ARGO -.-> DEV

    subgraph MONITORING[Monitoring Namespace]
        PROM[Prometheus]
        RULES[Recording and Alerting Rules]
        PROM --> RULES
    end

    PROM -.->|Scrape metrics| AS
    PROM -.->|Scrape metrics| TS
    PROM -.->|Scrape metrics| NS
```


## 3. Application Request Lifecycle

```mermaid
sequenceDiagram
    actor User
    participant Auth as Auth Service
    participant DB as MySQL
    participant Task as Task Service
    participant Notify as Notify Service

    User->>Auth: POST /register
    Auth->>Auth: Hash password with bcrypt
    Auth->>DB: Store user
    DB-->>Auth: User created
    Auth-->>User: Registration successful

    User->>Auth: POST /login
    Auth->>DB: Retrieve user
    DB-->>Auth: User credentials
    Auth->>Auth: Verify password
    Auth-->>User: JWT access token

    User->>Task: POST /tasks + JWT
    Task->>Task: Validate JWT
    Task->>Task: Store task in memory
    Task->>Notify: POST /notify

    alt Notification request successful
        Notify->>Notify: Process and log event
        Notify-->>Task: Success
    else Notification request fails
        Task->>Task: Record notification failure
    end

    Task-->>User: Task created

    User->>Task: GET /tasks + JWT
    Task->>Task: Validate JWT and filter tasks
    Task-->>User: User task list
```



