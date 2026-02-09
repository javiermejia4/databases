variable "environment" {
  type        = string
  description = "Environment (test, development, perf, production)"
}

variable "region" {
  type        = string
  default     = "us-west-2"
  description = "Primary AWS Region"
}

variable "region2" {
  type        = string
  default     = "us-east-1"
  description = "Secondary AWS Region "
}

variable "ms_ports_sg" {
  type        = map(any)
  description = "existing security group sg_microsoft_ports"
  default = {
    test        = "sg-XXXXXXXXXXXXXXXXX"
    development = "sg-XXXXXXXXXXXXXXXXX"
    perf        = "sg-XXXXXXXXXXXXXXXXX"
    production  = "sg-XXXXXXXXXXXXXXXXX"
  }
}

variable "env_prefix" {
  type        = map(any)
  description = "used to define hostname"
  default = {
    test        = "t-"
    development = "d-"
    perf        = "pf-"
    production  = "p-"
  }
}

variable "region_prefix" {
  type        = map(any)
  description = "used to define hostname"
  default = {
    us-west-2 = "w-"
    us-east-1 = "e-"
  }
}

variable "env_mongodb_sg" {
  type = map(any)
  default = {
    test        = "sg-XXXXXXXXXXXXXXXXX"
    development = "sg-XXXXXXXXXXXXXXXXX"
    perf        = "sg-XXXXXXXXXXXXXXXXX"
    production  = "sg-XXXXXXXXXXXXXXXXX"
  }
}

variable "software_bucket" {
  type = map(string)
  default = {
    test        = "sre-software-bucket-nonprod"
    development = "sre-software-bucket-nonprod"
    perf        = "sre-software-bucket-nonprod"
    production  = "sre-software-bucket-prod"
  }
}

variable "mongodb_ssh_keys" {
  type        = map(string)
  sensitive   = true
  description = "database team key pair name"
  default = {
    test        = "/*supersecretkeypair*/"
    development = "/*supersecretkeypair*/"
    perf        = "/*supersecretkeypair*/"
    production  = "/*supersecretkeypair*/"
  }
}

variable "key_name" {
  type        = map(any)
  sensitive   = true
  description = "sre team key pair name"
  default = {
    test        = "sre-database-keypair-nonprod"
    development = "sre-database-keypair-nonprod"
    perf        = "sre-database-keypair-nonprod"
    production  = "sre-database-keypair-prod"
  }
}