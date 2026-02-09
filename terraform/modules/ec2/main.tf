resource "aws_instance" "this" {
  ami                     = var.ami
  instance_type           = var.instance_type
  key_name                = var.key_name
  subnet_id               = var.subnet_id
  iam_instance_profile    = var.iam_instance_profile
  vpc_security_group_ids  = var.vpc_security_group_ids_list
  disable_api_termination = var.disable_api_termination
  disable_api_stop        = var.disable_api_stop
  user_data_base64        = var.user_data_base64

  root_block_device {
    volume_size           = var.root_block_device.volume_size
    volume_type           = var.root_block_device.volume_type
    delete_on_termination = var.root_block_device.delete_on_termination
    encrypted             = var.root_block_device.encrypted
  }

  tags = {
    Name        = var.name
    Environment = var.environment
    Role        = "MongoDB"
    OS          = "AmazonLinux2023"
  }
}
