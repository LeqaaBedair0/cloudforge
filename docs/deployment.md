# CloudForge Deployment Guide

## 1. Prerequisites

- Linux or WSL2
- Git
- Docker Engine
- Terraform
- kubectl
- Kind
- Helm
- curl, jq and OpenSSL

Kubernetes-specific tools are only required for the Kubernetes deployment approach.

## 2. Clone the Repository

```bash
git clone https://github.com/LeqaaBedair0/cloudforge.git
cd cloudforge
```

CloudForge supports two independent deployment approaches:

- Terraform with standalone Docker
- Kubernetes with Argo CD

## 3. Option A — Terraform Deployment

This approach provisions the application without requiring a Kubernetes cluster.

### Initialize the environment

```bash
cd infrastructure/terraform/environments/dev

terraform init
terraform validate
```

### Generate local credentials

```bash
if [ ! -f terraform.tfvars ]; then
  (
    umask 077
    cat > terraform.tfvars <<EOF
database_password = "$(openssl rand -hex 24)"
root_password = "$(openssl rand -hex 24)"
jwt_secret = "$(openssl rand -hex 32)"
EOF
  )
fi
```

Never commit credentials, Terraform state files or saved execution plans.

### Provision infrastructure

```bash
terraform plan
terraform apply -parallelism=2
```

Terraform provisions:

- One isolated Docker network
- Three application containers
- One MySQL container
- One persistent database volume
- Required container images

### Verify deployment

```bash
terraform output
docker ps

curl http://localhost:8000/ready
curl http://localhost:3000/ready
```

Both readiness endpoints should return a successful response.

## 4. Option B — Kubernetes Deployment

### Create the cluster

From the repository root:

```bash
kind create cluster \
  --config infrastructure/kind/cluster.yaml

kubectl config use-context kind-cloudforge
kubectl get nodes
```

### Create namespaces

```bash
kubectl apply -f kubernetes/base/namespaces.yaml
```

### Create application secrets

Run this command only when initializing a fresh environment.

```bash
kubectl create secret generic app-secrets \
  --from-literal=DB_USER=cloudforge \
  --from-literal=DB_PASSWORD="$(openssl rand -hex 24)" \
  --from-literal=MYSQL_ROOT_PASSWORD="$(openssl rand -hex 24)" \
  --from-literal=JWT_SECRET="$(openssl rand -hex 32)" \
  -n dev
```

Do not regenerate database credentials for an existing initialized database.

### Install Envoy Gateway

```bash
helm install eg \
  oci://docker.io/envoyproxy/gateway-helm \
  --version v1.10.0 \
  -n envoy-gateway-system \
  --create-namespace
```

```bash
kubectl apply -f kubernetes/base/gateway/gatewayclass.yaml
```

### Install Argo CD

```bash
kubectl create namespace argocd

kubectl apply -n argocd \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

Wait for the essential Argo CD components to become ready.

### Deploy CloudForge

```bash
kubectl apply -f gitops/applications/dev.yaml
```

Argo CD retrieves the development configuration from the infrastructure repository and synchronizes the Kubernetes resources.

### Verify deployment

```bash
kubectl get pods -n dev
kubectl get svc -n dev
kubectl get pvc -n dev
kubectl get applications -n argocd
```

The application workloads should become ready, and Argo CD should report successful synchronization.

### Access the application

Open two separate terminals:

```bash
kubectl port-forward -n dev svc/auth-service 8000:8000
```

```bash
kubectl port-forward -n dev svc/task-service 3000:3000
```

Direct service port forwarding allows application testing without requiring an external load balancer.

MetalLB is optional for this quick-start procedure. Its address pool must be adapted to the local Kind Docker network before installation and configuration.

## 5. Application Integration Test

The following commands work with either deployment approach.

### Register a user

```bash
curl -fsS -X POST http://localhost:8000/register \
  -H "Content-Type: application/json" \
  -d '{"username":"demo-user","password":"DemoPass123!"}'
```

### Authenticate

```bash
TOKEN=$(curl -fsS -X POST http://localhost:8000/login \
  -H "Content-Type: application/json" \
  -d '{"username":"demo-user","password":"DemoPass123!"}' \
  | jq -er '.token')
```

### Create a task

```bash
curl -fsS -X POST http://localhost:3000/tasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"title":"CloudForge deployment test"}'
```

### Retrieve tasks

```bash
curl -fsS http://localhost:3000/tasks \
  -H "Authorization: Bearer $TOKEN" | jq
```

### Verify notification processing

For Kubernetes:

```bash
kubectl logs -n dev deployment/notify-service --tail=10
```

For Terraform:

```bash
docker logs --tail 10 cloudforge-tf-dev-notify
```

A successful task creation should generate a task_created notification event.

## 6. Optional Monitoring

For the Kubernetes deployment:

```bash
kubectl apply -k monitoring/prometheus/standalone

kubectl scale deployment prometheus \
  --replicas=1 -n monitoring

kubectl port-forward -n monitoring \
  svc/prometheus 9090:9090
```

Open http://localhost:9090.

Example PromQL queries:

```promql
up
```

```promql
sum by (job) (http_requests_total)
```

```promql
sum by (job) (rate(http_requests_total[15m]))
```

Monitoring is designed to run on demand on resource-constrained hardware.

## 7. Infrastructure Validation

```bash
terraform -chdir=infrastructure/terraform fmt -check -recursive

terraform -chdir=infrastructure/terraform/environments/dev init -backend=false

terraform -chdir=infrastructure/terraform/environments/dev validate
```

GitHub Actions also performs automated Terraform validation.

## 8. Stop or Remove Infrastructure

### Temporarily stop Terraform workloads

```bash
docker stop \
  cloudforge-tf-dev-task \
  cloudforge-tf-dev-auth \
  cloudforge-tf-dev-notify \
  cloudforge-tf-dev-mysql
```

This preserves the containers and database volume.

### Permanently remove Terraform infrastructure

```bash
cd infrastructure/terraform/environments/dev

terraform plan -destroy
terraform destroy
```

**Warning:** Terraform destroy removes the managed database volume and its stored data.

### Permanently remove the Kubernetes cluster

```bash
kind delete cluster --name cloudforge
```

**Warning:** Deleting the Kind cluster can permanently remove locally stored application data.

## 9. Operational Limitations

- Run one deployment approach at a time on resource-constrained hardware.
- The Kubernetes development environment has been tested locally.
- Staging and production overlays are not fully validated.
- Task data is stored in memory.
- MySQL is not configured for high availability.
- Terraform state is local and may contain sensitive credentials.
- External HTTPS and public cloud hosting are outside the current project scope.
- Grafana deployment is deferred.
- Prometheus monitoring is on demand rather than continuously available.
