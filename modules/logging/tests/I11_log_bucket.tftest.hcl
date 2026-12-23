mock_provider "aws" {}

run "AC4_logging_module_outputs_log_bucket_arn" {
  command = plan

  assert {
    condition     = output.log_bucket_arn != null
    error_message = "the logging module must output log_bucket_arn for use by other modules"
  }
}
