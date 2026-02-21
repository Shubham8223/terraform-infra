# =============================================================
# APP OUTPUTS
# =============================================================
output "app_ec2_instance_id" {
  description = "The ID of the APP EC2 instance"
  value       = module.app_ec2.instance_id
}

output "app_ec2_public_ip" {
  description = "The public IP of the APP EC2 instance"
  value       = module.app_ec2.public_ip
}

output "app_ec2_private_ip" {
  description = "The private IP of the APP EC2 instance"
  value       = module.app_ec2.private_ip
}

output "app_security_group_id" {
  description = "The Security Group ID used by APP EC2"
  value       = module.app_security_group.sg_id
}

# =============================================================
# DB OUTPUTS
# =============================================================
output "db_ec2_instance_id" {
  description = "The ID of the DB EC2 instance"
  value       = module.db_ec2.instance_id
}

output "db_ec2_public_ip" {
  description = "The public IP of the DB EC2 instance"
  value       = module.db_ec2.public_ip
}

output "db_ec2_private_ip" {
  description = "The private IP of the DB EC2 instance"
  value       = module.db_ec2.private_ip
}

output "db_security_group_id" {
  description = "The Security Group ID used by DB EC2"
  value       = module.db_security_group.sg_id
}

# =============================================================
# REDIS OUTPUTS
# =============================================================
output "redis_ec2_instance_id" {
  description = "The ID of the Redis EC2 instance"
  value       = module.redis_ec2.instance_id
}

output "redis_ec2_public_ip" {
  description = "The public IP of the Redis EC2 instance"
  value       = module.redis_ec2.public_ip
}

output "redis_ec2_private_ip" {
  description = "The private IP of the Redis EC2 instance"
  value       = module.redis_ec2.private_ip
}

output "redis_security_group_id" {
  description = "The Security Group ID used by Redis EC2"
  value       = module.redis_security_group.sg_id
}
