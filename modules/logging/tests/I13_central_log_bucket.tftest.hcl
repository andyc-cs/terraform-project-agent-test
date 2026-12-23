mock_provider "aws" {}

variables {
  name = "test-logs"
}

run "AC1_bucket_name_derived_from_name_input" {
  command = plan

  assert {
    condition     = strcontains(aws_s3_bucket.this.bucket, var.name)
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

run "AC3_public_access_block_all_four_settings" {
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
    condition     = aws_s3_bucket_server_side_encryption_configuration.this.rule[0].apply_server_side_encryption_by_default[0].sse_algorithm != null
    error_message = "server-side encryption must be configured on the bucket"
  }
}

run "AC5_bucket_arn_is_output" {
  command = plan

  assert {
    condition     = output.bucket_arn != null
    error_message = "the bucket ARN must be exposed as a module output"
  }
}
