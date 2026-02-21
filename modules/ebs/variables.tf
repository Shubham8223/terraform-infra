variable "instance_id" {
  description = "EC2 instance ID to attach the volume"
  type        = string
}

variable "volume_size" {
  description = "Size of the EBS volume in GB"
  type        = number
  default     = 30
}

variable "volume_type" {
  description = "Type of EBS volume"
  type        = string
  default     = "gp3"
}

variable "encrypted" {
  description = "Whether the volume should be encrypted"
  type        = bool
  default     = true
}

variable "instance_name" {
  description = "EC2 instance_name"
  type        = string
}
