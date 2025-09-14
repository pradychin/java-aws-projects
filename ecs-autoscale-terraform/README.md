# ECS Autoscale Monorepo

This repository contains **both** the infrastructure (Terraform) and the Spring Boot application.

## Structure
- `infra/` — Terraform for ECS Fargate + ALB + Lambda + autoscaling (remote backend via S3/DynamoDB)
  - `backend-bootstrap/` — one-time creation of S3 bucket and DynamoDB table for Terraform state
- `lambda/` — Python Lambda that publishes custom CloudWatch metric (requests/min)
- `utils/` — Java utility module (seasonal message)
- `app/` — Spring Boot app (uses utils) with `/hello`
- `.github/workflows/deploy.yml` — CI/CD: build JAR, build/push Docker to ECR, force ECS deployment
- `Dockerfile` — containers the built Spring Boot JAR

## Build
```bash
mvn -q -f parent-pom.xml -DskipTests package
```

## Deploy
Push to `main` with the following secrets set:
- `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`
- `ECR_REPOSITORY`, `ECS_CLUSTER`, `ECS_SERVICE`
