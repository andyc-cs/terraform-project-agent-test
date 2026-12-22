mock_provider "aws" {
  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::i6-mock-log-bucket"
    }
  }
}

variables {
  name = "i6-central-logs"
}

run "AC1_bucket_is_named_from_the_name_variable" {
  command = plan

  assert {
    condition     = strcontains(aws_s3_bucket.this.bucket, "i6-central-logs")
    error_message = "the log bucket's name must be built from var.name"
  }
}

run "AC1_bucket_name_follows_a_different_name" {
  command = plan

  variables {
    name = "other-estate-logs"
  }

  assert {
    condition     = strcontains(aws_s3_bucket.this.bucket, "other-estate-logs") && !strcontains(aws_s3_bucket.this.bucket, "i6-central-logs")
    error_message = "the log bucket's name must change with var.name, not be fixed"
  }
}

run "AC2_versioning_is_enabled" {
  command = plan

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "versioning must be enabled on the log bucket"
  }
}

run "AC3_public_access_is_blocked_on_all_four_settings" {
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

run "AC4_server_side_encryption_is_enabled" {
  command = plan

  assert {
    condition     = length(aws_s3_bucket_server_side_encryption_configuration.this.rule) > 0
    error_message = "the log bucket must have a server-side encryption rule"
  }

  assert {
    condition = alltrue([
      for r in aws_s3_bucket_server_side_encryption_configuration.this.rule :
      length(r.apply_server_side_encryption_by_default) == 1 &&
      contains(["AES256", "aws:kms", "aws:kms:dsse"], r.apply_server_side_encryption_by_default[0].sse_algorithm)
    ])
    error_message = "every encryption rule must apply a default server-side encryption algorithm"
  }
}

run "AC2_AC3_AC4_controls_apply_to_the_log_bucket" {
  command = apply

  assert {
    condition     = contains([aws_s3_bucket.this.id, aws_s3_bucket.this.bucket], aws_s3_bucket_versioning.this.bucket)
    error_message = "versioning must be configured on the log bucket itself"
  }

  assert {
    condition     = contains([aws_s3_bucket.this.id, aws_s3_bucket.this.bucket], aws_s3_bucket_public_access_block.this.bucket)
    error_message = "the public access block must be attached to the log bucket itself"
  }

  assert {
    condition     = contains([aws_s3_bucket.this.id, aws_s3_bucket.this.bucket], aws_s3_bucket_server_side_encryption_configuration.this.bucket)
    error_message = "encryption must be configured on the log bucket itself"
  }
}

run "AC5_bucket_arn_is_a_module_output" {
  command = apply

  assert {
    condition     = output.bucket_arn == "arn:aws:s3:::i6-mock-log-bucket"
    error_message = "the module must output the log bucket's ARN as bucket_arn"
  }
}
