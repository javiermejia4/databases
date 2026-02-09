data "aws_subnets" "private_subnets" {
  filter {
    name   = "tag:Name"
    values = [for name in var.subnet_name_private : name]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc.id]
  }
}