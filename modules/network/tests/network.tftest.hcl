mock_provider "aws" {}

variables {
  name = "test"
}

run "uses_the_given_cidr" {
  command = plan

  variables {
    cidr_block = "10.1.0.0/16"
  }

  assert {
    condition     = aws_vpc.this.cidr_block == "10.1.0.0/16"
    error_message = "the VPC must use the CIDR block it was given"
  }
}

run "tags_every_resource" {
  command = plan

  variables {
    tags = { environment = "test" }
  }

  assert {
    condition     = aws_vpc.this.tags["Name"] == "test" && aws_vpc.this.tags["environment"] == "test"
    error_message = "the VPC must carry its name and the given tags"
  }

  assert {
    condition     = alltrue([for s in aws_subnet.private : s.tags["environment"] == "test"])
    error_message = "every subnet must carry the given tags"
  }
}

run "one_public_and_one_private_subnet_per_zone" {
  command = plan

  variables {
    availability_zones = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
  }

  assert {
    condition     = length(aws_subnet.public) == 3 && length(aws_subnet.private) == 3
    error_message = "each zone must have one public and one private subnet"
  }

  assert {
    condition     = aws_subnet.private["eu-west-2c"].cidr_block == "10.0.102.0/24"
    error_message = "private subnets must take /24s from 10.0.100.0 upwards"
  }
}

run "public_subnets_do_not_assign_public_ips" {
  command = plan

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "public subnets must not assign public IPs by default"
  }
}

run "rejects_repeated_zones" {
  command = plan

  variables {
    availability_zones = ["eu-west-2a", "eu-west-2a"]
  }

  expect_failures = [var.availability_zones]
}
