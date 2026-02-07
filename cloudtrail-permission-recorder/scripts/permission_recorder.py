import argparse
import boto3
import time
import json

SERVICE_PREFIX_MAP = {
    "monitoring": "cloudwatch",
}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--log-group", required=True)
    parser.add_argument("--minutes", type=int, default=5)
    parser.add_argument("--region", default="us-east-1")
    parser.add_argument("--poll-seconds", type=int, default=30)
    parser.add_argument("--out", default="permissions.json")
    parser.add_argument("--principal-contains", help="Substring to match principal ARN")

    args = parser.parse_args()

    logs = boto3.client("logs", region_name=args.region)
    seen = set()
    permissions = {}

    print("Starting permission recorder...")

    while True:
        query = """
        fields eventSource, eventName, userIdentity.arn, errorCode
        | filter ispresent(eventName)
        """

        if args.principal_contains:
            query += f"""
            | filter userIdentity.arn like /{args.principal_contains}/
            """

        query += """
        | stats count() as calls by eventSource, eventName, userIdentity.arn, errorCode
        """

        start = logs.start_query(
            logGroupName=args.log_group,
            startTime=int(time.time()) - args.minutes * 60,
            endTime=int(time.time()),
            queryString=query,
        )

        query_id = start["queryId"]

        # wait for query
        status = "Running"
        while status == "Running":
            time.sleep(1)
            result = logs.get_query_results(queryId=query_id)
            status = result["status"]

        for row in result["results"]:
            data = {item["field"]: item["value"] for item in row}

            src = data.get("eventSource")
            name = data.get("eventName")

            if not src or not name:
                continue

            service = src.split(".")[0]
            iam_prefix = SERVICE_PREFIX_MAP.get(service, service)
            action = f"{iam_prefix}:{name}"

            if action not in seen:
                seen.add(action)
                permissions[action] = data
                print("NEW:", action)

        with open(args.out, "w") as f:
            json.dump(sorted(seen), f, indent=2)

        time.sleep(args.poll_seconds)

if __name__ == "__main__":
    main()
