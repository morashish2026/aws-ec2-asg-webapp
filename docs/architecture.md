# Architecture & Security Design

## High-Level Architecture

```mermaid
flowchart LR
    User["User / Browser"] -->|HTTP :80| ALB["Application Load Balancer (Public Subnets)"]
    ALB -->|HTTP :3000| ASG["EC2 Auto Scaling Group (Private Subnets)"]
    ASG -->|Pull Image| ECR["Amazon ECR (Immutable Tags + Scan)"]
    ASG -->|Logs| CW["CloudWatch Logs & Alarms"]
    ASG -->|Outbound via| NAT["NAT Gateway (Public Subnet)"]
    Admin["Engineer (No SSH)"] -->|Session Manager| SSM["AWS SSM"] --> ASG
```

## Security Controls Implemented

| Layer | Control | Why It Matters |
|---|---|---|
| **Network** | EC2 in private subnets, ALB in public subnets | Instances have no public IPs and are unreachable directly from the internet |
| **Access** | Zero SSH (port 22 closed); AWS SSM Session Manager | Eliminates SSH key management and bastion host attack surface |
| **Compute** | IMDSv2 enforced (`http_tokens = "required"`) | Mitigates SSRF attacks attempting to steal IAM credentials from metadata |
| **Storage** | EBS gp3 encrypted at rest | Protects OS and container layers at rest |
| **Container** | Multi-stage Dockerfile, non-root `appuser`, Alpine base | Minimizes image size and blast radius if the app process is compromised |
| **Registry** | ECR immutable tags + scan-on-push + lifecycle policy | Prevents tag overwriting and catches CVEs early |
| **IAM** | Least-privilege EC2 role + GitHub Actions OIDC | No long-lived AWS access keys in GitHub Secrets |
| **App** | `helmet` security headers + `/health` + graceful `SIGTERM` | Clean ALB deregistration during ASG scale-in or rolling updates |
