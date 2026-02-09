variable "region" {}

variable "environment" {}

variable "vpc_name" {
  type = map(string)
  default = {
    test        = "cloud-domain-vpc"
    development = "cloud-domain-vpc"
    perf        = "cloud-domain-vpc"
    production  = "cloud-domain-vpc"
  }
}

variable "subnet_name_private" {
  type = map(string)
  default = {
    test        = "cloud.domain-private-subnet*"
    development = "cloud.domain-private-subnet*"
    perf        = "cloud.domain-private-subnet*"
    production  = "cloud.domain-private-subnet*"
  }
}
