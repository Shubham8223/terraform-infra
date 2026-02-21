# -----------------------------
# EC2 & IAM related variables
# -----------------------------
variable "ami_id" {
  description = "AMI ID to use for the EC2 instance. If not provided, the latest Ubuntu AMI will be used."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type, e.g., t3.micro, t3.medium."
  type        = string
}

variable "instance_name" {
  description = "EC2 instance_name"
  type        = string
}


variable "subnet_id" {
  description = "The subnet ID where the EC2 instance will be launched."
  type        = string
}

variable "vpc_id" {
  description = "The vpc ID where the EC2 instance will be launched."
  type        = string
}

variable "key_name" {
  description = "The name of the SSH key pair to access the EC2 instance."
  type        = string
}

variable "sg_id" {
  description = "Security Group ID to attach to the EC2 instance."
  type        = string
  default     = ""
}

variable "role_name" {
  description = "IAM Role name to attach to the EC2 instance."
  type        = string
}


variable "instance_profile_name" {
  description = "Instance profile name for the EC2 instance."
  type        = string
}

variable "additional_policy_arns" {
  type = list(string)
  default = []
}

variable "sg_name" {
  type = string
  default = "default-sg"
}


# -----------------------------
# Redis related variables
# -----------------------------
variable "redis_queue_pass" {
  description = "Password for Redis queue"
  type        = string
}

variable "redis_cache_pass" {
  description = "Password for Redis cache"
  type        = string
}




# -----------------------------
# External EBS related variables
# -----------------------------
variable "volume_id" {
  description = "Optional existing EBS volume ID to attach. If provided, Terraform will attach this instead of creating a new volume"
  type        = string
  default     = ""
}

variable "ebs_volume_size" {
  description = "Size of the external EBS volume (GB)"
  type        = number
  default     = 100
}

variable "ebs_volume_type" {
  description = "Type of EBS volume to create (gp3, gp2, io2, etc.)"
  type        = string
  default     = "gp3"
}

variable "ebs_encrypted" {
  description = "Whether the external EBS volume should be encrypted"
  type        = bool
  default     = true
}

