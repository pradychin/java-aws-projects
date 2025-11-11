
# Spring SQS Lambda

A sample AWS Lambda function built using Java 17 and Spring Cloud Function, integrated with Amazon SQS and DLQ.

## 🛠️ Tech Stack
- Java 17
- Spring Cloud Function
- AWS Lambda
- Amazon SQS
- Maven

## 📦 Build

```bash
mvn clean package
```

## 🚀 Deploy to AWS

Use AWS Console or CLI:
```bash
aws lambda create-function ...
```

## 🔄 Trigger from SQS

```bash
aws lambda create-event-source-mapping ...
```

## ❓ DLQ

If the function throws an error 3 times, the message moves to a configured DLQ.
