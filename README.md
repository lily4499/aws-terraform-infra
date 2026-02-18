
# Terraform AWS Infrastructure (Modules + Environments) — Real “Ops” IaC Project

A real-world Infrastructure-as-Code project where I use **Terraform modules** + **separate environments (dev/prod)** to provision AWS infrastructure **consistently, safely, and repeatably**—the same way an ops team does it.

This repo follows best practices like **remote Terraform state** stored in **S3** with **DynamoDB state locking** so there are **no team conflicts**.

---

## Problem

In real operations, manually creating AWS resources (VPCs, subnets, security groups, EC2, load balancers, etc.) causes:

- **Configuration drift** (changes happen and nobody remembers what)
- **Inconsistent environments** (dev ≠ staging ≠ prod)
- **Slow rebuilds** (incident recovery takes too long)
- **No clean audit trail** (hard to prove what was deployed)
- **Risky changes** (one wrong click can break production)

---

## Solution

I built this AWS infrastructure using **Terraform** so infrastructure is:

- **Version-controlled** (Git tracks every change)
- **Repeatable** (same code → same results every time)
- **Modular** (reusable modules: network, alb, compute)
- **Safe for ops** (plan before apply + remote state locking)
- **Easy to rebuild** (fast environment recreation during incidents)

My ops workflow:

1. Write/change Terraform code
2. Run **terraform fmt/validate**
3. Run **terraform plan** (review changes)
4. Run **terraform apply** (provision)
5. Validate using AWS CLI + browser test (ALB DNS)
6. Remote state + locking (S3 + DynamoDB)
7. Destroy cleanly when needed

---

## What this project deploys

**AWS resources (per environment):**

- **VPC**
  - 2 public subnets (ALB)
  - 2 private subnets (EC2 app instances)
  - Internet Gateway + public route table
  - (Optional) NAT Gateway for private outbound traffic (recommended for prod; disabled for labs)
- **Application Load Balancer (Public)**
  - Listener on port 80
  - Target group health checks
- **Compute**
  - Launch Template
  - Auto Scaling Group in private subnets
  - NGINX demo app via user_data
- **Remote Terraform state**
  - S3 bucket (versioned)
  - DynamoDB table (state locking)

---

## Architecture Diagram

![Architecture Diagram](screenshots/architecture.png)

> This diagram shows Terraform provisioning AWS infrastructure using a remote state backend (S3 for storing state and DynamoDB for locking), creating a VPC with public and private subnets where users reach the private EC2 app through a public Application Load Balancer.

---

## Repo structure (Modules + Environments)

```text
terraform-aws-infra/
├── modules/
│   ├── network/        # VPC + subnets + routes (+ optional NAT)
│   ├── alb/            # ALB + listener + target group + ALB SG
│   └── compute/        # Launch template + ASG + App SG + user_data
├── envs/
│   ├── dev/            # dev environment (own tfstate)
│   └── prod/           # prod environment (own tfstate)
└── screenshots/
```

**Screenshot — Repo structure (modules + envs)**
![Modules + envs structure](screenshots/01-modules-env-structure.png)

---

## Prerequisites

* AWS account + IAM user/role with permissions for: VPC, EC2, ELBv2, AutoScaling, S3, DynamoDB
* AWS CLI installed and configured
* Terraform installed

Check versions:

```bash
aws --version
terraform version
```

---

## Step-by-step CLI 

### 1) Create the project structure

```bash
mkdir -p terraform-aws-infra/{modules,envs/dev,envs/prod,screenshots}
cd terraform-aws-infra
```

What I’m doing: building a real ops repo layout with **modules** and **per-env deployments**.

---

### 2) Configure AWS authentication

```bash
aws configure
aws sts get-caller-identity
```

What I’m checking: I confirm I’m logged into the correct AWS account before deploying anything.

---

### 3) Create remote state + locking (S3 + DynamoDB) (one time)

#### 3.1 Create an S3 bucket for Terraform state (us-east-1)

Replace `YOUR_BUCKET_NAME` with a globally unique bucket name.

```bash
aws s3api create-bucket \
  --bucket lily2026-s3-bucket \
  --region us-east-1
```

Enable versioning (best practice):

```bash
aws s3api put-bucket-versioning \
  --bucket lily2026-s3-bucket  \
  --versioning-configuration Status=Enabled
```

(Optional but recommended) Enable encryption:

```bash
aws s3api put-bucket-encryption \
  --bucket lily2026-s3-bucket  \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'
```

**Screenshot — S3 backend bucket created (state storage)**
![S3 backend bucket](screenshots/02-backend-s3-created.png)

---

#### 3.2 Create DynamoDB table for state locking (no team conflicts)

```bash
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

Verify:

```bash
aws dynamodb describe-table --table-name terraform-state-lock --output table
```

**Screenshot — DynamoDB lock table created (state locking)**
![DynamoDB state lock](screenshots/03-dynamodb-lock-table.png)

---

## Deploy DEV (envs/dev)

DEV has its **own backend** and **its own remote state file**:

* `key = envs/dev/terraform.tfstate`

### 4) Initialize Terraform (DEV)

```bash
cd envs/dev
terraform init -reconfigure -backend-config=backend.hcl
```

**Screenshot — DEV terraform init (remote backend)**
![Dev init](screenshots/04-dev-terraform-init.png)

---

### 5) Validate + format (DEV)

```bash
terraform fmt -recursive
terraform validate
```

---

### 6) Plan (DEV)

```bash
terraform plan -var-file=dev.tfvars -out tfplan
```

**Screenshot — DEV terraform plan**
![Dev plan](screenshots/05-dev-terraform-plan.png)

---

### 7) Apply (DEV)

```bash
terraform apply tfplan
```

**Screenshot — DEV terraform apply**
![Dev apply](screenshots/06-dev-terraform-apply.png)

---

### 8) Verify (DEV)

Get the ALB DNS:

```bash
terraform output alb_dns_name
```

Open the DNS in the browser and confirm the page loads.

**Screenshot — DEV ALB DNS working (browser proof)**
![Dev ALB working](screenshots/07-dev-alb-working.png)

---

## Deploy PROD (envs/prod)

PROD has its **own backend** and **its own remote state file**:

* `key = envs/prod/terraform.tfstate`

### 9) Initialize Terraform (PROD)

```bash
cd ../prod
terraform init -reconfigure -backend-config=backend.hcl
```

**Screenshot — PROD terraform init (remote backend)**
![Prod init](screenshots/08-prod-terraform-init.png)

---

### 10) Plan (PROD)

```bash
terraform plan -var-file=prod.tfvars -out tfplan
```

**Screenshot — PROD terraform plan**
![Prod plan](screenshots/09-prod-terraform-plan.png)

---

### 11) Apply (PROD)

```bash
terraform apply tfplan
```

**Screenshot — PROD terraform apply**
![Prod apply](screenshots/10-prod-terraform-apply.png)

---

### 12) Verify (PROD)

```bash
terraform output alb_dns_name
```

Open in browser → confirm it loads.

**Screenshot — PROD ALB DNS working (browser proof)**
![Prod ALB working](screenshots/11-prod-alb-working.png)

---

**Screenshot — Remote state**
![Remote State](screenshots/12-remote-state.png)

---

## Useful AWS CLI verification (optional proof)

VPC:

```bash
aws ec2 describe-vpcs --query "Vpcs[*].{VpcId:VpcId,Cidr:CidrBlock}" --output table
```

Subnets:

```bash
aws ec2 describe-subnets --query "Subnets[*].{SubnetId:SubnetId,Cidr:CidrBlock,Az:AvailabilityZone}" --output table
```

Instances:

```bash
aws ec2 describe-instances --query "Reservations[*].Instances[*].{Id:InstanceId,State:State.Name,Type:InstanceType,PrivateIP:PrivateIpAddress}" --output table
```

ALB:

```bash
aws elbv2 describe-load-balancers --query "LoadBalancers[*].{Name:LoadBalancerName,DNS:DNSName,State:State.Code}" --output table
```

---

## Destroy (clean teardown)

Destroy DEV:

```bash
cd envs/dev
terraform destroy -var-file=dev.tfvars
```

Destroy PROD:

```bash
cd ../prod
terraform destroy -var-file=prod.tfvars
```

**Screenshot — Terraform destroy**
![Destroy](screenshots/12-destroy.png)

(Optional) Remove backend resources (lab only):

```bash
aws dynamodb delete-table --table-name terraform-state-lock
aws s3 rb s3://YOUR_BUCKET_NAME --force
```

---

## Outcome

At the end of this project:

* I can provision AWS infrastructure **from scratch** using Terraform modules
* I can deploy consistent environments using **envs/dev** and **envs/prod**
* I follow real ops workflow: **init → fmt/validate → plan → apply → verify**
* I use **remote state + DynamoDB locking** to prevent team conflicts
* I can prove results using **CLI output + Terraform logs + browser validation**
* I can destroy everything cleanly to control cost

---

## Troubleshooting

### 1) Error acquiring the state lock

Cause: another Terraform process is running, or the lock didn’t clear.

Fix:

```bash
terraform force-unlock <LOCK_ID>
```

---

### 2) AccessDenied / IAM permission errors

Cause: IAM user/role doesn’t have enough permissions.

Fix:

```bash
aws sts get-caller-identity
```

Then confirm IAM policies allow actions for VPC/EC2/ELB/S3/DynamoDB.

---

### 3) Wrong backend / wrong environment state

Cause: using the wrong `backend.hcl` or wrong folder.

Fix: always run terraform inside the correct env folder:

```bash
cd envs/dev   # or envs/prod
terraform init -reconfigure -backend-config=backend.hcl
```

---

### 4) ALB DNS not loading

Cause: target group failing health checks, security groups blocking traffic, instances not serving.

Fix checklist:

* ALB SG allows inbound **80** from your IP (or 0.0.0.0/0 for demo)
* App SG allows inbound **80** from **ALB SG**
* Target group health checks show **healthy**
* User data installed nginx and started the service

---

### 5) NAT Gateway cost too high

Cause: NAT Gateway costs can add up in labs.

Fix:

* Set `enable_nat_gateway = false` in dev
* Destroy resources immediately after testing

---


