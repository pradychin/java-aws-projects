#!/usr/bin/env python3
import argparse, subprocess, os, sys, time
import boto3
from botocore.exceptions import ClientError

def run(cmd, cwd=None):
    print(">>", " ".join(cmd))
    res = subprocess.run(cmd, cwd=cwd, check=True)
    return res.returncode == 0

def build():
    run(["mvn", "-q", "-DskipTests", "package"])

def jar_path():
    # matches shade plugin classifier 'all'
    return os.path.join("target", "lambda-java-sample-1.0.0-all.jar")

def ensure_function(lambda_client, function_name):
    try:
        lambda_client.get_function(FunctionName=function_name)
        return True
    except ClientError as e:
        if e.response["Error"]["Code"] == "ResourceNotFoundException":
            return False
        raise

def create(lambda_client, args, code_bytes):
    print(f"Creating function {args.function} ...")
    resp = lambda_client.create_function(
        FunctionName=args.function,
        Runtime="java17",
        Role=args.role_arn,
        Handler="com.example.handler.HelloHandler::handleRequest",
        Code={"ZipFile": code_bytes},
        Timeout=10,
        MemorySize=512,
        Publish=True,
        Description="Sample Java Lambda deployed from jumpbox"
    )
    print("Created version:", resp.get("Version"))

def update(lambda_client, args, code_bytes):
    print(f"Updating function {args.function} ...")
    resp = lambda_client.update_function_code(
        FunctionName=args.function,
        ZipFile=code_bytes,
        Publish=True
    )
    print("Updated to version:", resp.get("Version"))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--function", required=True, help="Lambda function name")
    ap.add_argument("--region", default=os.getenv("AWS_REGION", "us-east-1"))
    ap.add_argument("--role-arn", required=True, help="IAM role ARN for Lambda execution")
    args = ap.parse_args()

    build()
    jar = jar_path()
    if not os.path.exists(jar):
        print("Jar not found:", jar, file=sys.stderr)
        sys.exit(2)

    with open(jar, "rb") as f:
        code = f.read()

    session = boto3.session.Session(region_name=args.region)
    lambda_client = session.client("lambda")

    if ensure_function(lambda_client, args.function):
        update(lambda_client, args, code)
    else:
        create(lambda_client, args, code)

    print("Done. Invoke with:")
    print(f"aws lambda invoke --function-name {args.function} --payload '{{\"name\":\"Sireesha\"}}' out.json --region {args.region}")
    print("cat out.json")

if __name__ == "__main__":
    main()
