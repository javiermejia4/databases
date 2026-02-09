resource "aws_ebs_volume" "ebs" {
  for_each          = var.ebs_volumes
  availability_zone = each.value.availability_zone
  encrypted         = true
  type              = each.value.type
  iops              = each.value.iops
  throughput        = each.value.throughput
  size              = each.value.size

  tags = merge(var.tags, {
    Name        = each.key
    environment = var.environment
  })
}

resource "aws_volume_attachment" "attach-ebs" {
  for_each    = var.ebs_volumes
  device_name = each.value.device_name
  instance_id = each.value.instance_id
  volume_id   = aws_ebs_volume.ebs[each.key].id
}