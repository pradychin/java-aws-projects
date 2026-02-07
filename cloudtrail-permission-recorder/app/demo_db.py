import json
import boto3
import pymysql

REGION = "us-east-1"

def main():
    sm = boto3.client("secretsmanager", region_name=REGION)

    # Update this ARN from terraform output (or paste it)
    secret_arn = input("Paste secret ARN: ").strip()
    endpoint   = input("Paste RDS endpoint (hostname only): ").strip()

    secret = sm.get_secret_value(SecretId=secret_arn)
    creds = json.loads(secret["SecretString"])

    conn = pymysql.connect(
        host=endpoint,
        user=creds["username"],
        password=creds["password"],
        database=creds["dbname"],
        port=3306,
        connect_timeout=10,
    )

    with conn.cursor() as cur:
        cur.execute("SELECT NOW();")
        print("DB time:", cur.fetchone()[0])

    conn.close()
    print("Done.")

if __name__ == "__main__":
    main()
