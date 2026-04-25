# Spring Boot 2 + Spring 5 + ElastiCache Redis + ECS Fargate

Minimal app to validate Redis cache access from ECS/Fargate to AWS ElastiCache.

## What this creates

- Spring Boot 2.7.x REST app
- Redis cache through Spring Cache abstraction
- Docker image
- ECR repository
- ECS Fargate service
- Public Application Load Balancer
- Single-node ElastiCache Redis in the default VPC
- Security groups so only ECS can reach Redis

> This starter uses Redis without AUTH to match your old setup. See the bottom for how to add AUTH/TLS later.

---

## Endpoints

After deployment, use the ALB DNS name:

```bash
curl http://ALB_DNS/actuator/health
curl http://ALB_DNS/api/cache/hello/john
curl http://ALB_DNS/api/cache/hello/john
curl -X DELETE http://ALB_DNS/api/cache/hello/john
```

The first GET computes and caches. The second GET returns the same cached timestamp.

---

## Prerequisites

- AWS CLI configured
- Terraform >= 1.5
- Docker
- Java 17 recommended for local build, although Boot 2.7 also supports older Java versions

---

## 1. Build locally and push to ECR

### Create infra first, but deploy ECS with placeholder image

```bash
cd infra
terraform init
terraform apply
```

Terraform outputs:

```bash
ecr_repository_url = ...
alb_dns_name = ...
```

### Login to ECR

```bash
aws ecr get-login-password --region us-east-1 \
  | docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com
```

### Build and push

```bash
cd ../app
docker build -t redis-cache-demo .
docker tag redis-cache-demo:latest ECR_REPOSITORY_URL:latest
docker push ECR_REPOSITORY_URL:latest
```

### Force ECS to pull the new image

```bash
cd ../infra
terraform apply
```

Or:

```bash
aws ecs update-service \
  --cluster redis-cache-demo-cluster \
  --service redis-cache-demo-service \
  --force-new-deployment \
  --region us-east-1
```

---

## 2. Test with Postman

Use:

```text
GET http://ALB_DNS/api/cache/hello/john
GET http://ALB_DNS/api/cache/hello/john
DELETE http://ALB_DNS/api/cache/hello/john
GET http://ALB_DNS/api/cache/hello/john
```

---

## 3. GitHub Actions option

Add these repository secrets:

```text
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION=us-east-1
ECR_REPOSITORY=redis-cache-demo
```

Then push to `main`. The workflow builds and pushes `latest`.

After image push, run:

```bash
aws ecs update-service \
  --cluster redis-cache-demo-cluster \
  --service redis-cache-demo-service \
  --force-new-deployment \
  --region us-east-1
```

---

## 4. Later port to Spring Boot 3 / Spring 6

Change in `pom.xml`:

```xml
<version>3.3.5</version>
```

Then update Redis config keys from:

```properties
spring.redis.host=...
spring.redis.port=...
```

to:

```properties
spring.data.redis.host=...
spring.data.redis.port=...
```

For this app, the Java source code should need little or no change because it does not use `javax.*`.

---

## 5. If ElastiCache AUTH/TLS is enabled later

For ElastiCache Redis AUTH, do not invent a password in the app. The AUTH token is configured on the Redis replication group and should be stored in Secrets Manager or SSM Parameter Store.

Spring Boot 2 style:

```properties
spring.redis.ssl=true
spring.redis.password=${REDIS_PASSWORD}
```

Spring Boot 3 style:

```properties
spring.data.redis.ssl.enabled=true
spring.data.redis.password=${REDIS_PASSWORD}
```

In Terraform, Redis AUTH requires transit encryption. You would set:

```hcl
transit_encryption_enabled = true
auth_token                 = var.redis_auth_token
```

Do not hardcode the token in Terraform files. Use Secrets Manager, SSM, or CI variables.
