output "instance_profile_name" {
  value = var.create_role ? aws_iam_instance_profile.this[0].name : var.instance_profile_name
}