# lambda-java-sample (Jumpbox flow)

This repo contains:
- A minimal Java 17 AWS Lambda (HelloHandler)
- A Python deploy script (`deploy.py`) that builds & deploys the lambda
- Example IAM policies for the function role and the jumpbox instance profile

## Build
```bash
mvn -q -DskipTests package
```
The artifact is produced at `target/lambda-java-sample-1.0.0-all.jar`.

## Local test (optional)
```bash
mvn test
```

## Deploy
See `deploy.py` usage:
```bash
python3 deploy.py --function MyHelloFn --region us-east-1 --role-arn arn:aws:iam::<ACCOUNT_ID>:role/lambda-basic-exec
```
