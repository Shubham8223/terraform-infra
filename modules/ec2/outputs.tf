output "instance_id" {
  description = "The ID of the created EC2 instance."
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "The public IP address assigned to the EC2 instance."
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "The private IP address assigned to the EC2 instance."
  value       = aws_instance.this.private_ip
}
