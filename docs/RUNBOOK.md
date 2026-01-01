# AWS ECS RDS Terraform RUNBOOK

## Summary

This document serves as the **runbook** for a Spring Boot application deployed on AWS using **ECS Fargate, ALB, RDS, and Terraform**.

The goal of this runbook is to enable:

- Smooth operational handover
- Safe day-2 operations
- Clear ownership boundaries
- Faster troubleshooting

This system is **production-grade**, follows **least-privilege security**, and is fully reproducible via Infrastructure as Code.

---

## System Overview

### What this system does

The **queryless data viewer** app that allows authorized users (developers, testers, stakeholders) to view application data via a browser **without direct database access**.

Key outcomes:

- Eliminates repetitive DBA query requests
- Reduces blast radius of DB access
- Improves productivity for non-DB users

---

## High-Level Architecture

```
Internet
   ↓
Application Load Balancer (Public)
   ↓
ECS Fargate Service (Private Subnets)
   ↓
RDS PostgreSQL (Private DB Subnets)
```

### Core AWS Services Used

- Amazon VPC (custom, non-default)
- Application Load Balancer (ALB)
- Amazon ECS (Fargate)
- Amazon RDS (PostgreSQL)
- AWS Secrets Manager
- AWS IAM
- Terraform (IaC)

---

## Environment Details

| Item | Value |
| --- | --- |
| AWS Region | us-east-1 |
| Environment | Production |
| Container Runtime | ECS Fargate |
| Database | PostgreSQL (RDS) |
| IaC Tool | Terraform |

---

## Networking Design

### VPC

- Custom VPC (not default)
- CIDR: `10.0.0.0/16`

### Subnets

| Type | Purpose | Internet Access |
| --- | --- | --- |
| Public | ALB | IGW |
| Private App | ECS Tasks | NAT Gateway |
| Private DB | RDS | None |

### Routing

- Public subnets route via Internet Gateway
- Private app subnets route outbound traffic via NAT
- Private DB subnets have no internet routes

---

## Security Model

### Security Groups (Tier-Based)

| Tier | Allowed Ingress |
| --- | --- |
| ALB | HTTP :80 from Internet |
| ECS App | 8080 from ALB SG |
| RDS | 5432 from ECS App SG |

> No CIDR-based DB access is allowed.
> 

---

## Identity & Access Management (IAM)

### ECS Task Execution Role

Purpose:

- Pull container image from ECR
- Fetch secrets from Secrets Manager
- Push logs to CloudWatch

Permissions:

- `AmazonECSTaskExecutionRolePolicy`
- `secretsmanager:GetSecretValue` (scoped)

### ECS Task Role

Purpose:

- Reserved for application-level AWS API calls

> Note: Secrets injected via task definition are fetched by the execution role, not the task role.
> 

---

## Secrets Management

### Secret Name

```
queryless-data/prod/db/postgres
```

### Stored Keys

- `username`
- `password`
- `jdbc_url`

### Injection Method

- Injected as environment variables at runtime via ECS task definition
- No secrets stored in code, Docker image, or Git

---

## Application Deployment

### Container Image

- Stored in Amazon ECR
- Referenced via Terraform variable

### ECS Task Definition

- CPU: 0.5 vCPU
- Memory: 1 GB
- Port: 8080
- Secrets injected at startup

### ECS Service

- Desired count: 1
- Runs in private subnets
- Integrated with ALB target group
- Rolling deployments enabled

---

## Accessing the Application

### Application URL

- Retrieved via Terraform output:

```
output "alb_dns_name"
```

Example:

```
http://queryless-data-prod-alb-xxxx.us-east-1.elb.amazonaws.com
```

---

## Operational Procedures

### Deploying a New Application Version

1. Build and push new Docker image to ECR
2. Update `app_image` variable in Terraform
3. Run:
    
    ```
    terraform apply
    ```
    
4. ECS performs rolling deployment automatically

### Restarting the Application

Option 1: Force new deployment

- ECS → Service → Update → Force new deployment

Option 2: Terraform

```
terraform apply
```

---

## Monitoring & Logs

### Logs

- CloudWatch Logs
- Log group auto-created by ECS

### Health Checks

- ALB health check endpoint:

```
/actuator/health

```

---

## Common Failure Scenarios & Fixes

### Issue: Task stuck in PROVISIONING

- Check IAM execution role permissions
- Ensure secret access is allowed

### Issue: DB connection failure

- Validate `jdbc_url` format in Secrets Manager
- Check DB security group ingress

### Issue: ALB target unhealthy

- Verify container port
- Verify health check path

---

## Backup & Recovery

- RDS automated backups enabled
- Recovery via RDS snapshot restore
- ECS tasks are stateless and recover automatically

---

## Known Limitations

- HTTP only (HTTPS not enabled yet)
- Single-task service (no autoscaling)
- No CI/CD pipeline yet

---

## Future Improvements

- HTTPS with ACM
- Auto Scaling for ECS service
- GitHub Actions CI/CD
- Terraform module refactoring
- Observability dashboards

---

## Final Notes

This system was:

- Built manually first to validate behavior
- Fully codified using Terraform
- Hardened through real-world debugging

This runbook is intended to support **long-term maintainability**, not just initial deployment.

---