mock_provider "aws" {}

variables {
  name = "test"
}

run "AC1_enforces_no_public_ip_on_launch" {
  command = apply

  override_resource {
    target = aws_subnet.public
    values = {
      map_public_ip_on_launch = true
    }
  }

  expect_failures = [aws_subnet.public]
}
