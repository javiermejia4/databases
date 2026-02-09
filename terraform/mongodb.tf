module "mongodb" {
  source = "./modules/ec2"

  for_each = local.instances

  name                        = "${lookup(var.region_prefix, var.region)}${lookup(var.env_prefix, var.environment)}-db-0${each.value.instance_key}"
  ami                         = each.value.ami
  instance_type               = each.value.instance_type
  key_name                    = lookup(var.key_name, var.environment)
  vpc_security_group_ids_list = [aws_security_group.mongodb_sg.id]
  subnet_id                   = each.value.subnet_id
  iam_instance_profile        = aws_iam_instance_profile.mongodb_profile.name
  environment                 = var.environment

  user_data_base64 = base64encode(templatefile("templates/mongodb-userdata.tpl", {
    INSTANCE_HOSTNAME = "${lookup(var.region_prefix, var.region)}${lookup(var.env_prefix, var.environment)}-db-0${each.value.instance_key}"
    S3_BUCKET         = lookup(var.software_bucket, var.environment)
    DB_KEYS           = lookup(var.mongodb_ssh_keys, var.environment)
    }
  ))

}

module "ebs_volumes_d2" {
  source = "./modules/ebs_volumes"

  for_each = local.instances

  ebs_volumes = {

    "data" = {
      availability_zone = module.mongodb[each.key].availability_zone
      type              = each.value.data_volume_type
      iops              = each.value.data_volume_iops
      throughput        = each.value.data_volume_throughput
      size              = each.value.data_volume_size
      device_name       = each.value.data_device_name
      instance_id       = module.mongodb[each.key].id
    }

    "backups" = {
      availability_zone = module.mongodb[each.key].availability_zone
      type              = each.value.backups_volume_type
      iops              = each.value.backups_volume_iops
      throughput        = each.value.backups_volume_throughput
      size              = each.value.backups_volume_size
      device_name       = each.value.backups_device_name
      instance_id       = module.mongodb[each.key].id
    }

    "logs" = {
      availability_zone = module.mongodb[each.key].availability_zone
      type              = each.value.logs_volume_type
      iops              = each.value.logs_volume_iops
      throughput        = each.value.logs_volume_throughput
      size              = each.value.logs_volume_size
      device_name       = each.value.logs_device_name
      instance_id       = module.mongodb[each.key].id
    }
  }

  tags        = {}
  name        = "${lookup(var.region_prefix, var.region)}${lookup(var.env_prefix, var.environment)}-db-0${each.value.instance_key}"
  environment = var.environment
}