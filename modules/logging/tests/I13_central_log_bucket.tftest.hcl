mock_provider "aws" {}

variables {
  name = "test-logs"
}

run "AC1_bucket_name_derived_from_name_input" {
  command = plan

  assert {
    condition     = aws_s3_bucket.this.bucket == var.name
    error_message = "the S3 bucket name must be derived from the name input"
  }
}

run "AC2_versioning_enabled" {
  command = plan

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "versioning must be enabled on the bucket"
  }
}

run "AC3_public_access_blocked" {
  command = plan

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls == true
    error_message = "block_public_acls must be true"
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_policy == true
    error_message = "block_public_policy must be true"
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.ignore_public_acls == true
    error_message = "ignore_public_acls must be true"
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.this.restrict_public_buckets == true
    error_message = "restrict_public_buckets must be true"
  }
}

run "AC4_server_side_encryption_enabled" {
  command = plan

  assert {
    condition     = alltrue([for r in aws_s3_bucket_server_side_encryption_configuration.this.rule : alltrue([for d in r.apply_server_side_encryption_by_default : d.sse_algorithm != ""])])
    error_message = "server-side encryption must be enabled on the bucket"
  }
}

run "AC5_bucket_arn_is_output" {
  command = apply

  assert {
    condition     = output.bucket_arn != null && output.bucket_arn != ""
    error_message = "the bucket ARN must be exposed as a module output"
  }
}
