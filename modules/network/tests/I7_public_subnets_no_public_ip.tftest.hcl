mock_provider "aws" {}

variables {
  name = "test"
}

run "AC1_no_public_subnet_maps_public_ip_with_default_zones" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "there must be one public subnet per default zone for this check to mean anything"
  }

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "no public subnet may map a public IP on launch"
  }
}

run "AC1_no_public_subnet_maps_public_ip_in_any_zone" {
  command = plan

  variables {
    availability_zones = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
  }

  assert {
    condition     = length(aws_subnet.public) == 3
    error_message = "there must be one public subnet per zone for this check to mean anything"
  }

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "no public subnet may map a public IP on launch, in any zone"
  }
}
