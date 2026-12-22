mock_provider "aws" {}

variables {
  name = "test"
}

run "AC1_flow_log_bucket_arn_is_optional" {
  command = plan

  assert {
    condition     = var.flow_log_bucket_arn == null || var.flow_log_bucket_arn == ""
    error_message = "flow_log_bucket_arn must be optional, with no bucket by default"
  }
}

run "AC1_flow_log_bucket_arn_is_accepted" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::central-logs"
  }

  assert {
    condition     = var.flow_log_bucket_arn == "arn:aws:s3:::central-logs"
    error_message = "the network module must take a flow_log_bucket_arn variable"
  }
}

run "AC2_one_flow_log_when_bucket_is_set" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::central-logs"
  }

  assert {
    condition     = length(aws_flow_log.this) == 1
    error_message = "setting flow_log_bucket_arn must create exactly one flow log"
  }
}

run "AC2_flow_log_is_delivered_to_the_bucket" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::central-logs"
  }

  assert {
    condition     = length(aws_flow_log.this) == 1 && alltrue([for f in aws_flow_log.this : f.log_destination_type == "s3"])
    error_message = "the flow log must be delivered to S3"
  }

  assert {
    condition     = length(aws_flow_log.this) == 1 && alltrue([for f in aws_flow_log.this : f.log_destination == "arn:aws:s3:::central-logs" || startswith(f.log_destination, "arn:aws:s3:::central-logs/")])
    error_message = "the flow log must be delivered to the bucket named by flow_log_bucket_arn"
  }
}

run "AC2_flow_log_captures_all_traffic" {
  command = plan

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::central-logs"
  }

  assert {
    condition     = length(aws_flow_log.this) == 1 && alltrue([for f in aws_flow_log.this : f.traffic_type == "ALL"])
    error_message = "the flow log must capture all traffic, accepted and rejected"
  }
}

run "AC2_flow_log_covers_the_vpc" {
  # The VPC's ID is only known once applied (against the mock provider).
  command = apply

  variables {
    flow_log_bucket_arn = "arn:aws:s3:::central-logs"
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
    error_message = "with no flow_log_bucket_arn there must be no flow log"
  }
}

run "AC3_no_flow_log_when_bucket_is_null" {
  command = plan

  variables {
    flow_log_bucket_arn = null
  }

  assert {
    condition     = length(aws_flow_log.this) == 0
    error_message = "with flow_log_bucket_arn null there must be no flow log"
  }
}
