# CloudTrail Permission Recorder

Derive least-privilege IAM roles using real CloudTrail runtime evidence.

## What this project does
- Records AWS API calls from CloudTrail
- Normalizes them into IAM actions
- Filters observer noise
- Generates minimal app IAM policies

## Tech stack
- Python (boto3)
- Terraform
- CloudTrail + CloudWatch Logs / CloudTrail Lake
- AWS IAM

## How to use
1. Deploy infra with Terraform
2. Assume empty app role
3. Run app
4. Observe AccessDenied
5. Add permissions incrementally

See `CloudTrail_Permission_Recorder_Study_Guide_DETAILED.pdf` for full walkthrough.
