# AWS ECS + RDS Deployment (Terraform)

Production-grade deployment of a **Java (Spring Boot) application** on AWS using **ECS Fargate, Application Load Balancer, RDS PostgreSQL, Secrets Manager, and Terraform**.

This repository demonstrates **real-world cloud engineering practices**, including secure networking, IAM least privilege, secrets injection, and Infrastructure as Code — validated manually first, then fully codified.

---

## What This Project Demonstrates

* End-to-end AWS infrastructure design (non-default VPC)
* Secure container deployment on ECS Fargate
* Private RDS PostgreSQL with controlled access
* Secrets injection using AWS Secrets Manager
* Clear separation of IAM execution vs task roles
* Pragmatic Terraform state management
* Production-style documentation and handover

---

## Architecture Overview

```
Internet
   ↓
Application Load Balancer (Public Subnets)
   ↓
ECS Fargate Service (Private App Subnets)
   ↓
RDS PostgreSQL (Private DB Subnets)
```

### Core AWS Services

* Amazon VPC (custom)
* Application Load Balancer (ALB)
* Amazon ECS (Fargate)
* Amazon RDS (PostgreSQL)
* AWS Secrets Manager
* AWS IAM
* Terraform

---

## Repository Structure

```
.
├── app/                  # Application artifact (JAR)
├── docker/               # Dockerfile (multi-stage build)
├── terraform/            # Infrastructure as Code
├── docs/                 # Runbooks & playbooks
├── .github/workflows/    # CI/CD (planned)
└── README.md
```

---

## Design Principles

* **Manual first, Terraform second** — validate behavior before codifying
* **Private by default** — only ALB is public
* **Least privilege IAM** — execution role ≠ task role
* **Secrets at runtime** — no credentials in code or images
* **Rebuildable infrastructure** — destroy and recreate safely

---

## Application Containerization

* Multi-stage Docker build
* Eclipse Temurin JRE for runtime
* Port `8080` exposed

### Local Validation

```bash
docker build -t incident-viewer:local -f docker/Dockerfile .
docker run --rm -p 8080:8080 incident-viewer:local
```

Spring profiles:

* `local` → H2
* `aws` → PostgreSQL (RDS)

---

## AWS Deployment Flow (High Level)

1. Build & validate Docker image locally
2. Push image to Amazon ECR
3. Provision infrastructure using Terraform:

   * VPC, subnets, routing, NAT
   * Security groups (tier-based)
   * RDS PostgreSQL
   * Secrets Manager
   * IAM roles
   * ECS Cluster, Task Definition, Service
   * Application Load Balancer
4. Access application via ALB DNS output

---

## Security Highlights

* ECS tasks run in **private subnets**
* Database is **never publicly accessible**
* Security groups reference **other security groups**, not CIDRs
* Secrets injected via ECS using Secrets Manager

> **Important:** Secrets injected in ECS task definitions are fetched by the **execution role**, not the task role.

---

## Documentation

This repository includes **production-style documentation**:

* **Deployment Playbook** — rebuild the system from scratch
* **Client Handover Runbook** — operate and support the system

See the `docs/` directory.

---

## Validation Checklist

* ECS task is RUNNING
* Target group shows HEALTHY
* Application reachable via ALB DNS
* Logs visible in CloudWatch

---

## Common Gotchas (Real-World)

* ECS secrets require **execution role** permissions
* JDBC URL must be stored in application-ready format
* Terraform delete failures may require `terraform state rm` due to IAM restrictions

These are documented intentionally.

---

## Future Enhancements

* HTTPS with ACM
* ECS auto-scaling
* CI/CD with GitHub Actions
* Terraform modules
* Cost optimization & teardown automation

---