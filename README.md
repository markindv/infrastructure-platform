# Infrastructure Platform

[![Compose CI](https://github.com/markindv/infrastructure-platform/actions/workflows/compose-ci.yml/badge.svg)](https://github.com/markindv/infrastructure-platform/actions/workflows/compose-ci.yml)
[![Kubernetes CI](https://github.com/markindv/infrastructure-platform/actions/workflows/kubernetes-ci.yml/badge.svg)](https://github.com/markindv/infrastructure-platform/actions/workflows/kubernetes-ci.yml)

## Overview

Production-style DevOps infrastructure project focused on containerized services, infrastructure as code, Kubernetes deployment, CI validation, monitoring configuration, and repeatable local workflows.

The repository is organized as an evolving infrastructure platform: each module adds one practical DevOps capability while keeping the stack reproducible and easy to extend.

## What This Project Demonstrates

| Area | Implementation |
| --- | --- |
| Pipeline as code | Declarative `Jenkinsfile` for validation, build, deployment, and health checks |
| CI validation | GitHub Actions workflows for Docker Compose and Helm validation |
| GitLab CI | Helm linting and template rendering with a pinned Helm container image |
| Jenkins automation | Jenkins controller image with Docker CLI, Compose plugin, and Buildx |
| Container orchestration | Multi-service Docker Compose environment |
| Infrastructure as code | Terraform configuration for a Yandex Cloud network, subnet, and virtual machine |
| Kubernetes | Workloads, services, storage, configuration, RBAC, networking, and batch resources |
| Helm packaging | Configurable Nginx deployment with a ServiceAccount and Prometheus exporter sidecar |
| Monitoring | Prometheus scrape configuration and a Grafana dashboard for Nginx metrics |
| Web service | Custom Nginx image serving static content |
| Database | PostgreSQL 17 with persistent Docker volume |
| Configuration | Environment-based PostgreSQL configuration via `.env` |

## Architecture

```mermaid
flowchart LR
    subgraph Source["Source Control"]
        repo["GitHub / GitLab repository"]
    end

    subgraph CI["CI / Automation"]
        ghaCompose["GitHub Actions<br/>Compose CI"]
        ghaK8s["GitHub Actions<br/>Kubernetes CI"]
        gitlab["GitLab CI<br/>Helm validation"]
        jenkins["Jenkins<br/>Jenkinsfile"]
    end

    subgraph Provisioning["Cloud Provisioning"]
        terraform["Terraform"]
        yandex["Yandex Cloud<br/>VPC + subnet + VM"]
    end

    subgraph Runtime["Runtime Environments"]
        compose["Docker Compose"]
        kubernetes["Kubernetes"]
        helm["Helm chart"]
        nginx["Nginx"]
        postgres["PostgreSQL 17"]
        exporter["Nginx Prometheus Exporter"]
        volume[("Persistent storage")]
    end

    subgraph Observability["Observability Assets"]
        prometheus["Prometheus<br/>scrape configuration"]
        grafana["Grafana<br/>Nginx dashboard"]
    end

    repo --> ghaCompose
    repo --> ghaK8s
    repo --> gitlab
    repo --> jenkins
    repo --> terraform
    terraform --> yandex
    ghaCompose --> compose
    jenkins --> compose
    ghaK8s --> helm
    gitlab --> helm
    compose --> nginx
    compose --> postgres
    postgres --> volume
    helm --> kubernetes
    kubernetes --> nginx
    kubernetes --> exporter
    exporter --> prometheus
    prometheus --> grafana
```

## Repository Structure

```text
infrastructure-platform/
├── .github/
│   └── workflows/
│       ├── compose-ci.yml
│       └── kubernetes-ci.yml
├── compose/
│   ├── .env.example
│   ├── Dockerfile
│   ├── README.md
│   ├── docker-compose.yml
│   └── index.html
├── jenkins/
│   ├── Dockerfile
│   └── docker-compose.yml
├── kubernetes/
│   ├── infrastructure-platform/
│   │   ├── templates/
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── values-dev.yaml
│   └── *.yaml
├── monitoring/
│   ├── grafana/
│   │   └── nginx-dashboard.json
│   └── prometheus/
│       └── prometheus.yml
├── terraform/
│   ├── main.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── variables.tf
│   └── versions.tf
├── .gitlab-ci.yml
├── Jenkinsfile
└── README.md
```

## Prerequisites

- Git
- Docker
- Docker Compose v2
- `curl` for local smoke testing

Additional tools are required only for the corresponding modules:

- Terraform `>= 1.15.0` and Yandex Cloud credentials for `terraform/`
- `kubectl` and access to a Kubernetes cluster for raw manifests
- Helm for the `infrastructure-platform` chart
- Prometheus, Grafana, and the required exporters to use the monitoring assets

For the Jenkins module:

- Docker socket access on the host
- A Linux host compatible with the Docker Compose and Buildx binaries installed in `jenkins/Dockerfile`

> Note: the current Jenkins image installs ARM64 Compose and Buildx binaries. If you run the project on an x86_64 host, update the download URLs in `jenkins/Dockerfile`.

## Quick Start

Clone the repository:

```bash
git clone https://github.com/markindv/infrastructure-platform.git
cd infrastructure-platform
```

Create the Compose environment file:

```bash
cp compose/.env.example compose/.env
```

Start the application stack:

```bash
docker compose -f compose/docker-compose.yml up -d --build
```

This command will:

- build images
- create the Compose network
- create containers
- start services

Expected output:

```text
[+] Building ...
[+] Running 3/3
 ✔ Network compose_default      Created
 ✔ Container compose_postgres   Started
 ✔ Container compose_nginx      Started
```

Verify that Nginx is responding:

```bash
curl http://localhost:8080
```

Expected response:

```text
Hello from Compose
```

Check running containers:

```bash
docker ps
```

Expected output:

```text
CONTAINER ID   IMAGE                    STATUS          PORTS                  NAMES
...            compose-nginx            Up ...          0.0.0.0:8080->80/tcp   compose_nginx
...            postgres:17              Up ...          5432/tcp               compose_postgres
```

Stop the application stack:

```bash
docker compose -f compose/docker-compose.yml down
```

## Compose Module

Purpose:

Provides a reproducible local infrastructure environment.

The `compose` module runs the application stack:

- `nginx`: custom image built from `compose/Dockerfile`
- `postgres`: PostgreSQL 17 configured through environment variables
- `postgres_data`: persistent Docker volume for database storage
- `compose/.env.example`: public environment template
- `compose/.env`: local runtime configuration, ignored by Git

## Terraform Module

Purpose:

Provisions a small Yandex Cloud environment with infrastructure as code.

The Terraform configuration creates:

- VPC network named `terraform-network`
- subnet `192.168.10.0/24` in `ru-central1-a`
- Ubuntu 24.04 LTS virtual machine with 2 vCPU and 4 GB RAM
- public NAT address for the virtual machine
- SSH access for the `dmitry` user through the local Ed25519 public key

The provider expects the service account key at `secrets/authorized_key.json` relative to the repository root. The file is excluded from Git.

Initialize and review the plan:

```bash
cd terraform
terraform init
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

Show the external IP and generated SSH command:

```bash
terraform output
```

Destroy the cloud resources when they are no longer needed:

```bash
terraform destroy
```

> Warning: `terraform apply` creates billable Yandex Cloud resources. Review the plan, cloud and folder IDs, credentials path, and SSH key before applying it.

## Kubernetes Manifests

Purpose:

Demonstrates common Kubernetes resource types in the `infra` namespace.

The standalone manifests include:

- Nginx `Deployment` with resource requests, limits, persistent storage, and startup, readiness, and liveness probes
- `StatefulSet` with two Nginx replicas, a headless Service, and per-pod volume claims
- NodePort Service and Ingress for `infra.local`
- ConfigMap and example Secret consumed by the Deployment
- ServiceAccount with namespace and cluster-level RBAC examples
- Job, every-minute CronJob, and node-level DaemonSet
- PersistentVolumeClaim and an ingress-deny NetworkPolicy for pods labeled `app: database`

Create the namespace first, then apply the standalone manifests:

```bash
kubectl apply -f kubernetes/namespace.yaml
kubectl apply -f kubernetes/
```

Inspect the deployed resources:

```bash
kubectl get all -n infra
kubectl get ingress,pvc,networkpolicy -n infra
```

The Ingress requires an installed Ingress controller and local DNS or hosts-file mapping for `infra.local`. PersistentVolumeClaims require a compatible StorageClass in the cluster.

> Security note: `kubernetes/secret.yaml` contains the placeholder value `change-me` for demonstration only. Replace it and use an external secret-management solution for non-lab environments.

## Helm Chart

The chart in `kubernetes/infrastructure-platform` packages the Nginx workload for repeatable Kubernetes deployment.

Default behavior:

- deploy three Nginx replicas
- expose Nginx through a ClusterIP Service on port `80`
- create and use a dedicated ServiceAccount
- configure readiness and liveness probes
- run `nginx/nginx-prometheus-exporter:1.5.1` as a sidecar
- expose Nginx metrics through the Service on port `9113`
- mount an Nginx configuration that enables `/stub_status`

The development values override the replica count to `1` and pin Nginx to `1.27.5`.

Validate the chart locally:

```bash
helm lint ./kubernetes/infrastructure-platform \
  -f ./kubernetes/infrastructure-platform/values-dev.yaml

helm template infrastructure-platform \
  ./kubernetes/infrastructure-platform \
  -f ./kubernetes/infrastructure-platform/values-dev.yaml
```

Install or upgrade the development release:

```bash
helm upgrade --install infrastructure-platform \
  ./kubernetes/infrastructure-platform \
  --namespace infra \
  --create-namespace \
  -f ./kubernetes/infrastructure-platform/values-dev.yaml
```

Access Nginx and exporter metrics locally:

```bash
kubectl port-forward service/infrastructure-platform 8080:80 9113:9113 -n infra
```

```text
http://localhost:8080
http://localhost:9113/metrics
```

## Monitoring

The `monitoring` module contains configuration assets for Prometheus and Grafana.

Prometheus scrape jobs:

| Job | Default target | Purpose |
| --- | --- | --- |
| `prometheus` | `localhost:9090` | Prometheus self-monitoring |
| `node_exporter` | `localhost:9100` | Host metrics |
| `infrastructure-platform-nginx` | `localhost:9113` | Nginx exporter metrics |

The Grafana dashboard visualizes:

- Nginx exporter availability
- active connections
- HTTP request rate
- total HTTP requests

Use `monitoring/prometheus/prometheus.yml` as the Prometheus configuration and import `monitoring/grafana/nginx-dashboard.json` into Grafana.

The repository does not currently start Prometheus, Grafana, or Node Exporter. Run them separately and update the scrape targets when they are not reachable through `localhost`. For the Helm deployment, the Nginx exporter can be reached locally with the port-forward command shown above.

## GitHub Actions CI

The repository includes two GitHub Actions workflows.

### Compose CI

`.github/workflows/compose-ci.yml` runs when the Compose module or its workflow changes.

Pipeline stages:

1. Check required files
2. Copy `.env.example` to `.env`
3. Validate Docker Compose configuration
4. Start services
5. Run an HTTP smoke test against Nginx
6. Print container logs on failure
7. Stop services after the run

### Kubernetes CI

`.github/workflows/kubernetes-ci.yml` runs when Kubernetes files or its workflow change.

Pipeline stages:

1. Lint the Helm chart with development values
2. Render Kubernetes manifests with `helm template`

## GitLab CI

The root `.gitlab-ci.yml` provides equivalent Helm validation for GitLab.

The validation job:

- runs in `alpine/helm:3.17.3`
- starts when Kubernetes or GitLab CI files change
- executes `helm lint` with development values
- verifies successful manifest rendering with `helm template`

## Jenkins Module

The `jenkins` module provides a local Jenkins controller for pipeline experiments.

Purpose:

- Run Jenkins locally in Docker
- Execute Docker and Docker Compose commands from Jenkins
- Validate the same infrastructure stack through `Jenkinsfile`
- Practice pipeline-as-code without external infrastructure

Includes:

- `jenkins/Dockerfile`: Jenkins image with Docker CLI, Compose plugin, Buildx, and `curl`
- `jenkins/docker-compose.yml`: local Jenkins runtime on port `8081`
- `jenkins_home`: persistent Jenkins state volume
- Docker socket mount for host-level Docker access

Run:

```bash
docker compose -f jenkins/docker-compose.yml up -d --build
```

```text
http://localhost:8081
```

Security note:

- The Jenkins container mounts `/var/run/docker.sock`.
- This gives Jenkins high privileges on the host.
- The setup is appropriate for a local DevOps lab.
- Production Jenkins deployments should use isolated agents and stricter permissions.

## Jenkins Pipeline

The root `Jenkinsfile` defines a declarative pipeline with the following stages:

| Stage | Purpose |
| --- | --- |
| Check Docker | Verify Docker availability |
| Validate Compose | Validate infrastructure configuration |
| Build Images | Build application images |
| Deploy | Start application stack |
| Health Check | Verify successful deployment |

The pipeline is designed to prove that Jenkins can validate and operate the local infrastructure stack using pipeline-as-code.

## Operational Notes

- Do not commit real `.env` files, cloud keys, or Kubernetes secrets.
- Keep `.env.example` and sample configuration safe for public use.
- Use `docker compose logs` and `kubectl logs` when a workload fails to start.
- Use named volumes and PersistentVolumeClaims for stateful data.
- Prefer pinned image versions for repeatable deployments.
- Review Terraform plans before creating or changing cloud resources.
- Update Prometheus targets to match the network where exporters run.

## Current Limitations

This project is a practical DevOps lab and is not yet a production-ready platform.

Known areas for improvement:

- Monitoring services are not yet packaged into Docker Compose or Kubernetes resources
- Terraform uses fixed Yandex Cloud IDs and a local credentials path instead of input variables
- Terraform state is local and has no remote backend or locking configuration
- Compose and standalone Kubernetes manifests still use some unpinned image tags
- The standalone Secret is a placeholder manifest, not an encrypted secret workflow
- The Helm chart currently renders Deployment, Service, ServiceAccount, and Nginx ConfigMap resources only
- Kubernetes CI validates Helm rendering but does not run an integration test against a cluster
- No TLS, certificate automation, or production-grade ingress configuration is included

## Roadmap

Planned platform extensions:

- Package Prometheus, Grafana, and exporters for repeatable deployment
- Move Terraform environment settings to variables and add remote state
- Add external secrets management
- Add Kubernetes integration and policy checks to CI
- Add deployment environments for dev and staging
- Add automated delivery stages after validation

## Author

Dmitry Markin

- GitHub: [markindv](https://github.com/markindv)
