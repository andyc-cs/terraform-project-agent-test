mock_provider "aws" {}

variables {
  name = "test"
  # Zones deliberately out of lexical order, so "the first public subnet"
  # means the subnet in the first zone given, not the first map key.
  availability_zones = ["eu-west-2c", "eu-west-2a", "eu-west-2b"]
}

run "AC1_nat_gateway_disabled_by_default" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "enable_nat_gateway must default to false and create no NAT gateway"
  }
}

run "AC1_creates_exactly_one_nat_gateway" {
  command = plan

  variables {
    enable_nat_gateway = true
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "enable_nat_gateway = true must create exactly one NAT gateway, whatever the number of zones"
  }
}

# Comparing subnet IDs needs values the mock provider only generates on apply.
run "AC1_nat_gateway_in_first_public_subnet" {
  command = apply

  variables {
    enable_nat_gateway = true
  }

  assert {
    condition     = [for n in aws_nat_gateway.this : n.subnet_id] == [aws_subnet.public["eu-west-2c"].id]
    error_message = "the NAT gateway must sit in the public subnet of the first availability zone given"
  }
}

run "AC2_every_private_subnet_routes_through_nat_gateway" {
  command = apply

  variables {
    enable_nat_gateway = true
  }

  assert {
    condition = alltrue([
      for s in aws_subnet.private : anytrue([
        for a in aws_route_table_association.private : anytrue([
          for r in aws_route.private_nat :
          r.route_table_id == a.route_table_id &&
          r.destination_cidr_block == "0.0.0.0/0" &&
          contains([for n in aws_nat_gateway.this : n.id], r.nat_gateway_id)
        ]) if a.subnet_id == s.id
      ])
    ])
    error_message = "every private subnet must be associated with a route table that sends 0.0.0.0/0 to the NAT gateway"
  }

  assert {
    condition     = length(aws_route_table_association.private) == 3
    error_message = "each of the three private subnets must have exactly one route table association"
  }
}

run "AC3_no_nat_gateway_when_disabled" {
  command = plan

  variables {
    enable_nat_gateway = false
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "enable_nat_gateway = false must create no NAT gateway"
  }
}

run "AC3_no_private_default_route_when_disabled" {
  command = apply

  variables {
    enable_nat_gateway = false
  }

  assert {
    condition     = length(aws_route.private_nat) == 0
    error_message = "enable_nat_gateway = false must create no private default route"
  }

  assert {
    condition = alltrue([
      for a in aws_route_table_association.private : a.route_table_id != aws_route_table.public.id
    ])
    error_message = "private subnets must not get a default route by sharing the public route table"
  }
}
