variable "role_name" {
  type        = string
  description = "Name of the IAM role to create and attach to the EC2 instance."
}

variable "additional_policy_arns" {
  type        = list(string)
  description = "List of additional IAM policy ARNs to attach to the role (optional)."
  default     = []
}

variable "create_role" {
  type        = bool
  description = "If true, Terraform will create a new IAM role; if false, an existing role will be used."
  default     = true
}

variable "instance_profile_name" {
  type        = string
  default     = ""
  description = "Existing instance profile name when create_role = false"
}
