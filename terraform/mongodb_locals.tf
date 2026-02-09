locals {
  # Flatten to create a map for for_each
  instances = {
    for item in flatten([
      for env, config in local.env_configs : [
        for instance in config.instances : {
          key                       = "${env}-${instance.instance_key}"
          env                       = env
          ami                       = instance.ami
          instance_type             = instance.instance_type
          subnet_id                 = instance.subnet_id
          key_name                  = instance.key_name
          instance_key              = instance.instance_key
          data_volume_type          = instance.data_volume_type
          data_volume_iops          = instance.data_volume_iops
          data_volume_throughput    = instance.data_volume_throughput
          data_volume_size          = instance.data_volume_size
          data_device_name          = instance.data_device_name
          backups_volume_type       = instance.backups_volume_type
          backups_volume_iops       = instance.backups_volume_iops
          backups_volume_throughput = instance.backups_volume_throughput
          backups_volume_size       = instance.backups_volume_size
          backups_device_name       = instance.backups_device_name
          logs_volume_type          = instance.logs_volume_type
          logs_volume_iops          = instance.logs_volume_iops
          logs_volume_throughput    = instance.logs_volume_throughput
          logs_volume_size          = instance.logs_volume_size
          logs_device_name          = instance.logs_device_name
        }
      ] if config.enabled && env == var.environment
    ]) : item.key => item
  }

  env_configs = {
    "test" = {
      enabled = false
      instances = [
        {
          instance_key              = "1"
          ami                       = "ami-XXXXXXXXXXXXXX001"
          instance_type             = "r4.xlarge"
          subnet_id                 = module.vpc.private_subnets[0]
          key_name                  = "sre-cloud-key"
          data_volume_type          = "gp3"
          data_volume_iops          = "3000"
          data_volume_throughput    = "125"
          data_volume_size          = 20
          data_device_name          = "/dev/xvdd"
          backups_volume_type       = "gp3"
          backups_volume_iops       = "3000"
          backups_volume_throughput = "125"
          backups_volume_size       = 20
          backups_device_name       = "/dev/xvde"
          logs_volume_type          = "gp3"
          logs_volume_iops          = "3000"
          logs_volume_throughput    = "125"
          logs_volume_size          = 20
          logs_device_name          = "/dev/xvdf"
        },
        {
          instance_key              = "2"
          ami                       = "ami-XXXXXXXXXXXXXX001"
          instance_type             = "r4.xlarge"
          subnet_id                 = module.vpc.private_subnets[1]
          key_name                  = "sre-cloud-key"
          data_volume_type          = "gp3"
          data_volume_iops          = "3000"
          data_volume_throughput    = "125"
          data_volume_size          = 20
          data_device_name          = "/dev/xvdd"
          backups_volume_type       = "gp3"
          backups_volume_iops       = "3000"
          backups_volume_throughput = "125"
          backups_volume_size       = 20
          backups_device_name       = "/dev/xvde"
          logs_volume_type          = "gp3"
          logs_volume_iops          = "3000"
          logs_volume_throughput    = "125"
          logs_volume_size          = 20
          logs_device_name          = "/dev/xvdf"
        }
      ]
    },

    "development" = {
      enabled = false
      instances = [
        {
          instance_key              = "1"
          ami                       = "ami-XXXXXXXXXXXXXX001"
          instance_type             = "r4.xlarge"
          subnet_id                 = module.vpc.private_subnets[0]
          key_name                  = "sre-cloud-key"
          data_volume_type          = "gp3"
          data_volume_iops          = "3000"
          data_volume_throughput    = "125"
          data_volume_size          = 20
          data_device_name          = "/dev/xvdd"
          backups_volume_type       = "gp3"
          backups_volume_iops       = "3000"
          backups_volume_throughput = "125"
          backups_volume_size       = 20
          backups_device_name       = "/dev/xvde"
          logs_volume_type          = "gp3"
          logs_volume_iops          = "3000"
          logs_volume_throughput    = "125"
          logs_volume_size          = 20
          logs_device_name          = "/dev/xvdf"
        },
      ]
    }
  }
}