# Infrastructure Platform

[![Compose CI](https://github.com/markindv/infrastructure-platform/actions/workflows/compose-ci.yml/badge.svg)](https://github.com/markindv/infrastructure-platform/actions/workflows/compose-ci.yml)

## Overview

Production-style DevOps infrastructure project focused on containerized services, CI validation, Jenkins automation, and repeatable local workflows.

The repository is organized as an evolving infrastructure platform: each module adds one practical DevOps capability while keeping the stack reproducible and easy to extend.

## What This Project Demonstrates

| Area | Implementation |
| --- | --- |
| Pipeline as code | Declarative `Jenkinsfile` for validation, build, deployment, and health checks |
| CI validation | GitHub Actions workflow for Docker Compose validation and smoke testing |
| Jenkins automation | Jenkins controller image with Docker CLI, Compose plugin, and Buildx |
| Container orchestration | Multi-service Docker Compose environment |
| Web service | Custom Nginx image serving static content |
| Database | PostgreSQL 17 with persistent Docker volume |
| Configuration | Environment-based PostgreSQL configuration via `.env` |

## Architecture

```mermaid
flowchart LR
    subgraph Source["Source Control"]
        repo["GitHub repository"]
    end

    subgraph CI["CI / Automation"]
        gha["GitHub Actions<br/>compose-ci.yml"]
        jenkins["Jenkins<br/>Jenkinsfile"]
    end

    subgraph Runtime["Runtime Environment"]
        compose["Docker Compose"]

        subgraph Workloads["Workloads"]
            nginx["Nginx<br/>custom image"]
            postgres["PostgreSQL 17"]
        end

        volume[("postgres_data<br/>Docker volume")]
    end

    repo --> gha
    repo --> jenkins
    gha --> compose
    jenkins --> compose
    compose --> nginx
    compose --> postgres
    postgres --> volume
```

## Repository Structure

```text
infrastructure-platform/
├── .github/
│   └── workflows/
│       └── compose-ci.yml
├── compose/
│   ├── .env.example
│   ├── .gitignore
│   ├── Dockerfile
│   ├── README.md
│   ├── docker-compose.yml
│   └── index.html
├── jenkins/
│   ├── Dockerfile
│   └── docker-compose.yml
├── Jenkinsfile
└── README.md
```

## Prerequisites

- Git
- Docker
- Docker Compose v2
- `curl` for local smoke testing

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

## GitHub Actions CI

The repository includes `.github/workflows/compose-ci.yml`.

The workflow runs when the Compose module or workflow file changes.

Pipeline stages:

1. Check required files
2. Copy `.env.example` to `.env`
3. Validate Docker Compose configuration
4. Start services
5. Run an HTTP smoke test against Nginx
6. Print container logs on failure
7. Stop services after the run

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

- Do not commit real `.env` files or secrets.
- Keep `.env.example` safe for public use.
- Use `docker compose logs` when a service fails to start.
- Use named volumes for persistent PostgreSQL data.
- Prefer pinned image versions for production-grade environments.
- Add explicit health checks before using this stack beyond a lab environment.

## Current Limitations

This project is intentionally small and focused. It is not yet a production-ready platform.

Known areas for improvement:

- Pin container image versions instead of using `latest`
- Add Docker health checks to Compose services
- Add ShellCheck or linting for automation scripts when scripts are introduced
- Add PostgreSQL readiness checks
- Add monitoring with Prometheus and Grafana
- Add Terraform for infrastructure provisioning
- Add Kubernetes manifests or Helm chart
- Add secrets management for non-local environments

## Roadmap

Planned platform extensions:

- Monitoring (Prometheus + Grafana)
- Infrastructure as Code (Terraform)
- Container Orchestration (Kubernetes)
- Helm packaging
- Deployment environments for dev and staging
- More complete CI quality gates

## Author

Dmitry Markin

- GitHub: [markindv](https://github.com/markindv)
