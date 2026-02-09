output "private_subnets" {
  value = [for s in data.aws_subnets.private_subnets : s.id]
}

output "vpc_id" {
  value = data.aws_vpc.vpc.id
}

output "vpc_cidr" {
  value = data.aws_vpc.vpc.cidr_block
}