variable "name" {
  type        = string
  default     = ""
  description = "EC2 instance Name"
}

variable "environment" {
  type        = string
  default     = ""
  description = "Environment (test, development, perf, production)"
}

variable "tags" {
  type = map(string)
  default = {}
  description = "A map of tags to assign to the resource."
}

variable "ebs_volumes" {
  description = "variable Map of EBS volume configurations"
  type = map(object({
    availability_zone = string
    type              = string
    iops              = number
    throughput        = number
    size              = number
    device_name       = string
    instance_id       = string
  }))
}
