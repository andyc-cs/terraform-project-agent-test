mock_provider "aws" {}

variables {
  name = "test"
}

run "AC1_flow_log_bucket_arn_defaults_to_null" {
  command = plan

  assert {
    condition     = var.flow_log_bucket_arn == null
    error_message = "flow_log_bucket_arn must default to null when not set"
  }
}

run "AC2_flow_log_captures_all_traffic_to_bucket" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::central-logs-bucket"
  }

  assert {
    condition     = aws_flow_log.this[0].traffic_type == "ALL"
    error_message = "the flow log must capture ALL traffic"
  }

  assert {
    condition     = aws_flow_log.this[0].log_destination == "arn:aws:s3:::central-logs-bucket"
    error_message = "the flow log must deliver to the given S3 bucket ARN"
  }

  assert {
    condition     = aws_flow_log.this[0].log_destination_type == "s3"
    error_message = "the flow log destination type must be s3"
  }

  assert {
    condition     = aws_flow_log.this[0].vpc_id == aws_vpc.this.id
    error_message = "the flow log must be attached to the module's VPC"
  }
}

run "AC3_no_flow_log_without_bucket" {
  command = plan

  assert {
    condition     = length(aws_flow_log.this) == 0
    error_message = "no flow log must exist when flow_log_bucket_arn is not set"
  }
}
