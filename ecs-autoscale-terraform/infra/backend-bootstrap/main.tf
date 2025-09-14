resource "aws_s3_bucket" "tf" {
  bucket = var.state_bucket
}

resource "aws_s3_bucket_versioning" "tf" {
  bucket = aws_s3_bucket.tf.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_dynamodb_table" "lock" {
  name         = var.lock_table
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"
  attribute { 
    name = "LockID" 
    type = "S" 
  }
}

output "state_bucket" { value = aws_s3_bucket.tf.bucket }
output "lock_table"   { value = aws_dynamodb_table.lock.name  }
