variable "sg_name" {
  type        = string
  description = "Name of the security group to create if no existing one is provided."
}

variable "vpc_id" {
  type        = string
  description = "The ID of the VPC in which the security group will be created."
}

variable "create_sg" {
  type        = bool
  description = "Boolean flag — if true, create a new security group; if false, use an existing one."
}
