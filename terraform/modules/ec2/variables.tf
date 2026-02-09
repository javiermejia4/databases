variable "name" {
  type        = string
  default     = ""
  description = "EC2 instance Name"
}

variable "environment" {
  type        = string
  default     = ""
  description = "Environment"
}

variable "ami" {
  type        = string
  default     = ""
  description = "EC2 instance AMI"
}

variable "instance_type" {
  type        = string
  default     = ""
  description = "EC2 instance type"
}

variable "key_name" {
  type        = string
  default     = ""
  description = "EC2 instance key"
}

variable "vpc_security_group_ids_list" {
  type        = list(string)
  default     = []
  description = "List of security group IDs"
}

variable "subnet_id" {
  type        = string
  description = "(Optional) VPC Subnet ID to launch in"
}

variable "iam_instance_profile" {
  type        = string
  default     = ""
  description = "The IAM Instance Profile"
}

variable "disable_api_termination" {
  type        = bool
  default     = false
  description = "Disable API termination"
}

variable "disable_api_stop" {
  type        = bool
  default     = false
  description = "Disable API stop"
}

variable "user_data_base64" {
  type        = string
  default     = ""
  description = "user data in base64 encoding"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "A map of tags to assign to the resource."
}

variable "root_block_device" {
  type = object({
    volume_size           = number
    volume_type           = string
    delete_on_termination = bool
    encrypted             = bool
  })
  default = {
    volume_size           = "100"
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }
}
