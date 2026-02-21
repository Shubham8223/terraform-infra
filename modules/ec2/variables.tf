variable "ami_id" {
  description = "AMI ID to use for the EC2 instance. If not provided, a default AMI can be used."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type, e.g., t3.micro, t3.medium."
  type        = string
}

variable "subnet_id" {
  description = "The subnet ID where the EC2 instance will be launched."
  type        = string
}

variable "key_name" {
  description = "The name of the SSH key pair to access the EC2 instance."
  type        = string
}

variable "sg_id" {
  description = "Security Group ID to attach to the EC2 instance."
  type        = string
}

variable "role_name" {
  description = "IAM Role name to attach to the EC2 instance."
  type        = string
}

variable "user_data_script" {
  description = "User data script to run on EC2 instance launch."
  type        = string
  default     = ""
}

variable "instance_profile_name" {
  description = "Instance profile name for the EC2 instance."
  type        = string
}

variable "instance_name" {
  description = "Instance name for the EC2 instance."
  type        = string
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB."
  type        = number
}

variable "root_volume_type" {
  description = "Root EBS volume type, e.g., gp3, gp2."
  type        = string
}

variable "root_encrypted" {
  description = "Whether the root EBS volume should be encrypted."
  type        = bool
}
