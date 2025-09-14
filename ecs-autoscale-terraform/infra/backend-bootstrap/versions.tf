terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.0" }
  }
}
provider "aws" { region = var.aws_region }
variable "aws_region"    { default = "us-east-1" }
variable "state_bucket"  { description = "S3 bucket name for Terraform state" }
variable "lock_table"    { description = "DynamoDB table name for state locks" }
