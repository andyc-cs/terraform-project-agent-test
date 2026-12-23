mock_provider "aws" {}

variables {
  name = "test"
}

run "AC1_defaults_to_disabled" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "enable_nat_gateway must default to false, creating no NAT gateway"
  }
}

run "AC2_one_nat_gateway_when_enabled" {
  command = plan

  variables {
    enable_nat_gateway = true
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "exactly one NAT gateway must be created when enabled"
  }
}

run "AC2_nat_in_first_public_subnet" {
  command = apply

  variables {
    enable_nat_gateway = true
    availability_zones = ["eu-west-2a", "eu-west-2b"]
  }

  assert {
    condition     = aws_nat_gateway.this[0].subnet_id == aws_subnet.public["eu-west-2a"].id
    error_message = "the NAT gateway must be placed in the first public subnet"
  }
}

run "AC3_private_default_route_through_nat" {
  command = apply

  variables {
    enable_nat_gateway = true
    availability_zones = ["eu-west-2a", "eu-west-2b"]
  }

  assert {
    condition     = aws_route.private_internet[0].destination_cidr_block == "0.0.0.0/0"
    error_message = "private subnets must route 0.0.0.0/0 through the NAT gateway"
  }

  assert {
    condition     = aws_route.private_internet[0].nat_gateway_id == aws_nat_gateway.this[0].id
    error_message = "the private default route must use the NAT gateway"
  }

  assert {
    condition     = length(aws_route_table_association.private) == 2
    error_message = "every private subnet must be associated with the private route table"
  }
}

run "AC4_no_nat_gateway_when_disabled" {
  command = plan

  variables {
    enable_nat_gateway = false
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "no NAT gateway must exist when enable_nat_gateway is false"
  }
}

run "AC4_no_eip_when_disabled" {
  command = plan

  variables {
    enable_nat_gateway = false
  }

  assert {
    condition     = length(aws_eip.nat) == 0
    error_message = "no Elastic IP for NAT must exist when enable_nat_gateway is false"
  }
}

run "AC4_no_private_default_route_when_disabled" {
  command = plan

  variables {
    enable_nat_gateway = false
  }

  assert {
    condition     = length(aws_route.private_internet) == 0
    error_message = "no private default route must exist when enable_nat_gateway is false"
  }
}
