output "sg_id" {
  description = "ID of the created or provided security group"
  value       = var.create_sg ? aws_security_group.this[0].id : null
}

output "sg_name" {
  description = "Name of the created or provided security group"
  value       = var.create_sg ? aws_security_group.this[0].name : null
}

output "sg_arn" {
  description = "ARN of the created or provided security group"
  value       = var.create_sg ? aws_security_group.this[0].arn : null
}
