# AWS EC2 + ASG + ALB DevOps Portfolio Project

A production-structured, security-hardened web application and Terraform infrastructure project designed for AWS deployment.

## Repository Structure

```text
├── app/                         # Node.js Express web app, unit tests, multi-stage Dockerfile
│   ├── public/                  # Interactive dashboard UI
│   ├── src/                     # Express server & API routes (/health, /api/info, /api/tasks)
│   ├── test/                    # Node built-in test runner suite
│   └── Dockerfile               # Multi-stage, non-root container image
├── infra/                       # Modular Terraform IaC
│   ├── modules/                 # Reusable modules: vpc, ecr, iam, alb, compute, monitoring
│   └── envs/dev/                # Dev environment composition & example vars/backend
├── .github/workflows/           # CI/CD pipeline (test, Trivy scan, TF validate, OIDC deploy)
└── docs/                        # Architecture diagram & security controls
```

## Local Development

```bash
cd app
npm install
npm test
npm start
# Open http://localhost:3000
```

## Deploying to AWS (Manual / First-Time)

> Prerequisites: AWS CLI configured (`aws sts get-caller-identity`), Docker running, Terraform >= 1.5 installed.

1. **Create ECR repository first** (so we can push the container image before EC2 boots):
   ```bash
   cd infra/envs/dev
   terraform init
   terraform apply -target=module.ecr
   ```

2. **Build & push the Docker image to ECR**:
   ```bash
   # Replace <ACCOUNT_ID> and <REGION> (default us-east-1)
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com
   docker build -t <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/devops-portfolio-dev-webapp:v1.0.0 ../../../app
   docker push <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/devops-portfolio-dev-webapp:v1.0.0
   ```

3. **Provision the full AWS stack**:
   ```bash
   terraform apply
   ```

4. **Verify**:
   Open the `alb_url` output in your browser. Refreshing the page will show requests load-balanced across EC2 instances in the Auto Scaling Group.

5. **Clean up (avoid ongoing AWS charges)**:
   ```bash
   terraform destroy
   ```
