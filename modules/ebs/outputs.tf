output "volume_id" {
  value       = aws_ebs_volume.this.id
  description = "ID of the attached EBS volume"
}

output "volume_az" {
  value       = aws_ebs_volume.this.availability_zone
  description = "Availability Zone of the EBS volume"
}
