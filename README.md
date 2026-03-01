
# Terraform AWS Infrastructure (Modules + Environments) — Real “Ops” IaC Project

## Context

In a real operations team, infrastructure should not be created manually every time someone needs a VPC, subnets, EC2 instances, or a load balancer. That approach becomes messy very fast, especially when the same setup must exist in more than one environment like **dev** and **prod**.

In this project, I use **Terraform modules** and **separate environments** to provision AWS infrastructure in a way that is **consistent, reusable, and easy to manage**. I also use **remote Terraform state in S3** with **DynamoDB locking** so the infrastructure can be managed more safely in a team setting.

This project reflects how an ops team would manage infrastructure in a real company: standard structure, repeatable deployments, safer change control, and easier recovery.

---

## Problem

When AWS resources are created manually in the console, teams often run into the same problems:

* **Configuration drift** because changes happen manually and are not tracked well
* **Environment inconsistency** because dev and prod are built differently
* **Slow recovery** because rebuilding infrastructure takes too much time during incidents
* **Poor visibility** because it is hard to know what was deployed and when
* **Risky production changes** because one wrong manual update can affect live systems
* **Team conflicts** when more than one person works on the same Terraform state locally

These problems make operations slower, less reliable, and harder to troubleshoot.

---

## Solution

To solve this, I built the infrastructure using **Terraform** with a **modules + environments** design.

The solution includes:

* **Reusable Terraform modules** for common infrastructure components
* **Separate dev and prod environments**
* **Remote state stored in S3**
* **DynamoDB locking** to prevent Terraform state conflicts
* **Version-controlled infrastructure** so every change is tracked in Git
* **Repeatable deployment flow** so environments can be recreated safely

This makes the infrastructure easier to manage, easier to review, and easier to rebuild when needed.

---

## Architecture

This project deploys AWS infrastructure with the following design:

* A **VPC**
* **2 public subnets** for the Application Load Balancer
* **2 private subnets** for application EC2 instances
* **Internet Gateway** for public access
* **Application Load Balancer**
* **Launch Template**
* **Auto Scaling Group**
* **NGINX demo application**
* **S3 bucket** for remote Terraform state
* **DynamoDB table** for Terraform state locking

![Architecture Diagram](screenshots/architecture.png)

> This architecture shows Terraform provisioning AWS infrastructure through reusable modules while using S3 and DynamoDB for remote state management and locking. Traffic reaches the application through the public ALB, while the application instances remain in private subnets.

---

## Workflow

## 1. Build a clean modules + environments structure

**Goal:** organize the infrastructure the way a real ops team would manage it, with reusable modules and separate environment folders.

This project is structured so that shared logic lives inside modules, while environment-specific values are handled in **dev** and **prod** folders.

![Modules + envs structure](screenshots/01-modules-env-structure.png)

**What this screenshot should show:** the repository layout with `modules/`, `envs/dev`, `envs/prod`, and `screenshots/`.

---

## 2. Create remote Terraform state storage

**Goal:** make sure Terraform state is not stored only on a local machine.

I created an S3 bucket to store Terraform state remotely. This is important because it keeps the state file centralized and safer for team usage.

![S3 backend bucket](screenshots/02-backend-s3-created.png)

**What this screenshot should show:** the S3 backend bucket successfully created and ready to store Terraform state.

---

## 3. Add Terraform state locking

**Goal:** prevent two Terraform runs from changing infrastructure at the same time.

I created a DynamoDB lock table so Terraform can lock the state during plan/apply operations. This helps avoid corruption and team conflicts.

![DynamoDB state lock](screenshots/03-dynamodb-lock-table.png)

**What this screenshot should show:** the DynamoDB table used for Terraform state locking.

---

## 4. Initialize Terraform in the dev environment

**Goal:** connect the dev environment to the remote backend and prepare Terraform to manage resources.

This step confirms that the dev environment is using the remote backend correctly.

![Dev init](screenshots/04-dev-terraform-init.png)

**What this screenshot should show:** successful Terraform initialization in the dev environment using the backend configuration.

---

## 5. Review the dev infrastructure plan

**Goal:** verify what Terraform is about to create before applying any change.

This is an important ops habit because it helps catch mistakes before resources are provisioned.

![Dev plan](screenshots/05-dev-terraform-plan.png)

**What this screenshot should show:** Terraform plan output for the dev environment.

---

## 6. Deploy the dev environment

**Goal:** provision the AWS infrastructure for dev using Terraform.

At this stage, Terraform creates the infrastructure defined by the modules and variables for the dev environment.

![Dev apply](screenshots/06-dev-terraform-apply.png)

**What this screenshot should show:** successful Terraform apply for dev.

---

## 7. Verify that the dev application is reachable

**Goal:** confirm that the infrastructure is working end to end.

After deployment, I verify the ALB DNS in the browser to confirm traffic reaches the application successfully.

![Dev ALB working](screenshots/07-dev-alb-working.png)

**What this screenshot should show:** the application loading successfully through the dev ALB DNS.

---

## 8. Initialize Terraform in the prod environment

**Goal:** prepare the prod environment with its own backend state path.

This keeps prod infrastructure separate from dev while reusing the same module design.

![Prod init](screenshots/08-prod-terraform-init.png)

**What this screenshot should show:** successful Terraform initialization in the prod environment.

---

## 9. Review the prod infrastructure plan

**Goal:** confirm the prod changes before deployment.

This keeps production changes controlled and reviewable.

![Prod plan](screenshots/09-prod-terraform-plan.png)

**What this screenshot should show:** Terraform plan output for the prod environment.

---

## 10. Deploy the prod environment

**Goal:** provision production infrastructure with the same repeatable Terraform workflow.

This demonstrates that the same design can be used consistently across environments.

![Prod apply](screenshots/10-prod-terraform-apply.png)

**What this screenshot should show:** successful Terraform apply for prod.

---

## 11. Verify that the prod application is reachable

**Goal:** confirm that production is running correctly through the load balancer.

![Prod ALB working](screenshots/11-prod-alb-working.png)

**What this screenshot should show:** the application loading successfully through the prod ALB DNS.

---

## 12. Confirm remote state is being used correctly

**Goal:** prove that Terraform state is managed remotely and not only from a local machine.

![Remote State](screenshots/12-remote-state.png)

**What this screenshot should show:** the Terraform state stored remotely in S3.

---

## Business Impact

This project shows business value in several ways:

* **Faster infrastructure delivery** because environments can be deployed from code instead of manual setup
* **Better consistency** because dev and prod follow the same design pattern
* **Safer operations** because state locking reduces the chance of conflicting Terraform runs
* **Easier recovery** because infrastructure can be rebuilt using the same codebase
* **Better change tracking** because infrastructure changes are version-controlled
* **Improved team collaboration** because remote state makes shared infrastructure management more reliable

For an ops team, this means fewer manual mistakes, better deployment discipline, and a more reliable AWS foundation.

---

## Troubleshooting

### 1. Terraform state lock error

**Issue:** Terraform cannot acquire the lock.

**Possible cause:** another Terraform session is already running, or a lock was left behind.

**What to check:**

* Make sure nobody else is running Terraform
* Confirm the lock table is correct
* Use force unlock only when you are sure the lock is stale

---

### 2. Access denied errors

**Issue:** Terraform or AWS commands fail with permission errors.

**Possible cause:** the IAM user or role does not have enough permissions for services like VPC, EC2, ELB, S3, or DynamoDB.

**What to check:**

* Confirm the active AWS identity
* Review IAM permissions
* Make sure the correct AWS profile is being used

---

### 3. Wrong environment state

**Issue:** Terraform points to the wrong state or wrong environment.

**Possible cause:** Terraform was run from the wrong folder or initialized with the wrong backend config.

**What to check:**

* Make sure you are in `envs/dev` when working on dev
* Make sure you are in `envs/prod` when working on prod
* Reinitialize Terraform if needed

---

### 4. ALB DNS does not load

**Issue:** the browser cannot reach the application.

**Possible cause:**

* target group health checks are failing
* security groups are blocking traffic
* the web service on EC2 is not running correctly

**What to check:**

* ALB listener
* target group health
* EC2 instance state
* security group rules
* app startup behavior

---

### 5. Higher lab cost than expected

**Issue:** costs are increasing during testing.

**Possible cause:** long-running AWS resources like load balancers, EC2 instances, or optional NAT gateways.

**What to check:**

* destroy lab resources when finished
* keep prod-like resources only when needed
* review running services after testing

---

## Useful CLI

These are useful commands for validation and troubleshooting.

### Confirm AWS identity

```bash
aws sts get-caller-identity
```

### Check VPCs

```bash
aws ec2 describe-vpcs --query "Vpcs[*].{VpcId:VpcId,Cidr:CidrBlock}" --output table
```

### Check subnets

```bash
aws ec2 describe-subnets --query "Subnets[*].{SubnetId:SubnetId,Cidr:CidrBlock,Az:AvailabilityZone}" --output table
```

### Check EC2 instances

```bash
aws ec2 describe-instances --query "Reservations[*].Instances[*].{Id:InstanceId,State:State.Name,Type:InstanceType,PrivateIP:PrivateIpAddress}" --output table
```

### Check load balancers

```bash
aws elbv2 describe-load-balancers --query "LoadBalancers[*].{Name:LoadBalancerName,DNS:DNSName,State:State.Code}" --output table
```

### Check target health

```bash
aws elbv2 describe-target-health --target-group-arn <target-group-arn>
```

### Reinitialize Terraform backend

```bash
terraform init -reconfigure -backend-config=backend.hcl
```

### Validate Terraform code

```bash
terraform validate
```

### Format Terraform code

```bash
terraform fmt -recursive
```

### Review planned changes

```bash
terraform plan
```

### Force unlock Terraform state

```bash
terraform force-unlock <LOCK_ID>
```

---

## Cleanup

When testing is finished, all resources should be cleaned up to avoid unnecessary AWS cost.

Main cleanup targets:

* Auto Scaling Group
* Launch Template
* Load Balancer
* Target Group
* EC2 instances
* VPC resources
* S3 backend bucket
* DynamoDB lock table

Cleanup is an important part of ops work because it controls cost and keeps the environment tidy.

