mock_provider "aws" {}

variables {
  name = "test"
}

run "AC1_accepts_flow_log_bucket_arn" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::test-central-logs"
  }

  assert {
    condition     = var.flow_log_bucket_arn == "arn:aws:s3:::test-central-logs"
    error_message = "the network module must take a flow_log_bucket_arn variable"
  }
}

run "AC1_flow_log_bucket_arn_is_optional" {
  command = plan

  assert {
    condition     = var.flow_log_bucket_arn == null || var.flow_log_bucket_arn == ""
    error_message = "flow_log_bucket_arn must be optional and unset by default"
  }
}

run "AC2_one_flow_log_when_bucket_is_set" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::test-central-logs"
  }

  assert {
    condition     = length(aws_flow_log.this) == 1
    error_message = "exactly one flow log must exist when flow_log_bucket_arn is set"
  }
}

run "AC2_flow_log_captures_all_traffic" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::test-central-logs"
  }

  assert {
    condition     = alltrue([for f in aws_flow_log.this : f.traffic_type == "ALL"])
    error_message = "the flow log must capture all traffic, accepted and rejected"
  }
}

run "AC2_flow_log_delivers_to_the_bucket" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::test-central-logs"
  }

  assert {
    condition     = alltrue([for f in aws_flow_log.this : f.log_destination_type == "s3"])
    error_message = "the flow log must deliver to S3"
  }

  assert {
    condition     = alltrue([for f in aws_flow_log.this : f.log_destination == "arn:aws:s3:::test-central-logs"])
    error_message = "the flow log must deliver to the bucket given in flow_log_bucket_arn"
  }
}

run "AC2_flow_log_covers_the_vpc" {
  command = apply

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::test-central-logs"
  }

  assert {
    condition     = length(aws_flow_log.this) == 1 && alltrue([for f in aws_flow_log.this : f.vpc_id == aws_vpc.this.id])
    error_message = "the flow log must be attached to the module's VPC"
  }
}

run "AC3_no_flow_log_when_bucket_is_unset" {
  command = plan

  assert {
    condition     = length(aws_flow_log.this) == 0
    error_message = "no flow log may exist when flow_log_bucket_arn is unset"
  }
}
