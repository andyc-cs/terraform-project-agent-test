mock_provider "aws" {}

variables {
  name = "i12-test"
}

run "AC1_no_public_subnet_maps_public_ip_on_launch" {
  command = plan

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "no public subnet may set map_public_ip_on_launch to true"
  }
}
