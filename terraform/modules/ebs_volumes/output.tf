output "volume_ids" {
  value = {for k, v in aws_ebs_volume.ebs : k => v.id}
}
