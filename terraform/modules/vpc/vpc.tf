data "aws_vpc" "vpc" {
  filter {
    name   = "tag:Name"
    values = [lookup(var.vpc_name, var.environment)]
  }
}