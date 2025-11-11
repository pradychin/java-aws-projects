# AWS Java ECS/ECR Terraform Project – Step-by-Step Recap

## 1. Git & .gitignore Cleanup
- Created a `.gitignore` to exclude build, IDE, and Terraform state/output files.
- Cleaned up unnecessary files from the repository.

## 2. Terraform Infrastructure Setup
- Wrote/updated `main.tf` to define:
  - VPC, Subnet, Security Group
  - EFS File System and Mount Target
  - ECS Cluster, Task Definition, Service (with EFS mount)
  - IAM Role for ECS Task Execution
  - API Gateway resources
  - ECR Repository (`ebill`)
- Added output blocks for all key resources, including the ECR repository URL.

## 3. Terraform Commands
- Initialized Terraform:
  ```powershell
  terraform init
  ```
- Planned and applied infrastructure:
  ```powershell
  terraform plan -out plan.out
  terraform show -no-color plan.out > tf_plan_readable.txt
  terraform apply -auto-approve -input=false plan.out
  ```
- Saved outputs to a file:
  ```powershell
  terraform output > tf_outputs.txt
  ```

## 4. Manual Docker Image Build & Push
- Created ECR repo via Terraform.
- Built and pushed Docker image:
  ```powershell
  aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 418295678250.dkr.ecr.us-east-1.amazonaws.com
  mvn clean package
  docker build -t 418295678250.dkr.ecr.us-east-1.amazonaws.com/ebill:latest .
  docker push 418295678250.dkr.ecr.us-east-1.amazonaws.com/ebill:latest
  ```

## 5. GitHub Actions Workflow
- Created `.github/workflows/deploy.yml` to automate build, ECR push, and ECS update on push to main/qa/prod.
- Confirmed workflow triggers and branch safety.

## 6. Destroying Infrastructure
- Created `terraform_destroy.ps1` to clean up all resources:
  ```powershell
  .\terraform_destroy.ps1
  ```
  - This script runs `terraform destroy` and saves output to `destroy_output.txt`.

## 7. Troubleshooting & Outputs
- Used `tf_outputs.txt` to track all important resource IDs and ARNs.
- Added missing outputs as needed (e.g., ECR repository URL).

---

**Tip:**  
Before restarting, review `tf_outputs.txt` for resource info, and use `terraform init` and `terraform apply` to recreate infrastructure. Use the destroy script to clean up when done.
