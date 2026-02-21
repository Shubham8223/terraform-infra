# =============================================================
# APP EC2 + IAM + SG VARIABLES
# =============================================================

variable "app_ami_id" {
  description = "AMI ID for the application EC2 instance."
  type        = string
  default     = ""
}

variable "app_instance_type" {
  description = "Instance type for the application EC2 instance."
  type        = string
}

variable "app_instance_name" {
  description = "Name of the application EC2 instance."
  type        = string
}

variable "app_subnet_id" {
  description = "Subnet ID for the application EC2 instance."
  type        = string
}

variable "app_vpc_id" {
  description = "VPC ID for the application EC2 instance."
  type        = string
}

variable "app_key_name" {
  description = "SSH key pair name for the application EC2 instance."
  type        = string
}

variable "app_sg_id" {
  description = "Optional security group ID for the application instance."
  type        = string
  default     = ""
}

variable "app_sg_name" {
  description = "Name of the security group for application EC2."
  type        = string
  default     = "app-default-sg"
}

variable "app_role_name" {
  description = "IAM role name for the application EC2 instance."
  type        = string
}

variable "app_instance_profile_name" {
  description = "Instance profile name for application EC2."
  type        = string
}

variable "app_additional_policy_arns" {
  description = "Additional IAM policy ARNs for the application EC2 role."
  type        = list(string)
  default     = []
}

# -----------------------------
# APP Root Volume Variables
# -----------------------------
variable "app_root_volume_size" {
  description = "Root volume size (GB) for the app EC2 instance."
  type        = number
}

variable "app_root_volume_type" {
  description = "Root EBS volume type for the app EC2 instance."
  type        = string
}

variable "app_root_encrypted" {
  description = "Whether root EBS volume for app EC2 is encrypted."
  type        = bool
}


# =============================================================
# DB EC2 + IAM + SG VARIABLES
# =============================================================

variable "db_ami_id" {
  description = "AMI ID for the database EC2 instance."
  type        = string
  default     = ""
}

variable "db_instance_type" {
  description = "Database EC2 instance type."
  type        = string
}

variable "db_instance_name" {
  description = "Name of the database EC2 instance."
  type        = string
}

variable "db_subnet_id" {
  description = "Subnet ID for the database EC2 instance."
  type        = string
}

variable "db_vpc_id" {
  description = "VPC ID for the database EC2 instance."
  type        = string
}

variable "db_key_name" {
  description = "SSH key pair name for the database EC2 instance."
  type        = string
}

variable "db_sg_id" {
  description = "Optional SG ID for the DB server."
  type        = string
  default     = ""
}

variable "db_sg_name" {
  description = "Security group name for the database EC2."
  type        = string
  default     = "db-default-sg"
}

variable "db_role_name" {
  description = "IAM Role name for DB EC2 instance."
  type        = string
}

variable "db_instance_profile_name" {
  description = "Instance profile name for DB EC2 instance."
  type        = string
}

variable "db_additional_policy_arns" {
  description = "Additional IAM policies for database EC2."
  type        = list(string)
  default     = []
}

# -----------------------------
# DB Root Volume Variables
# -----------------------------
variable "db_root_volume_size" {
  description = "Root volume size (GB) for the DB EC2 instance."
  type        = number
}

variable "db_root_volume_type" {
  description = "Root EBS volume type for the DB EC2 instance."
  type        = string
}

variable "db_root_encrypted" {
  description = "Whether root EBS volume for DB EC2 is encrypted."
  type        = bool
}


# =============================================================
# REDIS EC2 + IAM + SG VARIABLES
# =============================================================

variable "redis_ami_id" {
  description = "AMI ID for the Redis EC2 instance."
  type        = string
  default     = ""
}

variable "redis_instance_type" {
  description = "Instance type for the Redis server."
  type        = string
}

variable "redis_instance_name" {
  description = "Name of the Redis EC2 instance."
  type        = string
}

variable "redis_subnet_id" {
  description = "Subnet ID for the Redis EC2 instance."
  type        = string
}

variable "redis_vpc_id" {
  description = "VPC ID for the Redis EC2 instance."
  type        = string
}

variable "redis_key_name" {
  description = "SSH key pair name for the Redis EC2 instance."
  type        = string
}

variable "redis_sg_id" {
  description = "Optional security group ID for Redis EC2."
  type        = string
  default     = ""
}

variable "redis_sg_name" {
  description = "Security group name for Redis EC2."
  type        = string
  default     = "redis-default-sg"
}

variable "redis_role_name" {
  description = "IAM Role name for Redis EC2 instance."
  type        = string
}

variable "redis_instance_profile_name" {
  description = "Instance profile name for Redis EC2 instance."
  type        = string
}

variable "redis_additional_policy_arns" {
  description = "Additional IAM policies for Redis EC2."
  type        = list(string)
  default     = []
}

# -----------------------------
# REDIS Root Volume Variables
# -----------------------------
variable "redis_root_volume_size" {
  description = "Root volume size (GB) for Redis EC2."
  type        = number
}

variable "redis_root_volume_type" {
  description = "Root EBS volume type for Redis EC2."
  type        = string
}

variable "redis_root_encrypted" {
  description = "Whether root EBS volume for Redis EC2 is encrypted."
  type        = bool
}


# =============================================================
# DATABASE SETUP VARIABLES (MySQL + MongoDB)
# =============================================================

variable "db_mysql_root_pass" {
  description = "MySQL root password."
  type        = string
}

variable "db_mysql_pluto_ops_pass" {
  description = "MySQL pluto_ops user password."
  type        = string
}

variable "db_mysql_db_name" {
  description = "MySQL database name."
  type        = string
}

variable "db_mongo_root_pass" {
  description = "MongoDB root password."
  type        = string
}

variable "db_mongo_db1_pass" {
  description = "MongoDB database 1 user password."
  type        = string
}

variable "db_mongo_db2_pass" {
  description = "MongoDB database 2 user password."
  type        = string
}


# =============================================================
# REDIS PASSWORD VARIABLES
# =============================================================

variable "redis_redis_cache_pass" {
  description = "Password for Redis cache instance."
  type        = string
}

variable "redis_redis_queue_pass" {
  description = "Password for Redis queue instance."
  type        = string
}


# =============================================================
# EBS VARIABLES (APP + DB + REDIS)
# =============================================================

variable "app_volume_id" {
  description = "Existing EBS volume ID for the app instance."
  type        = string
  default     = ""
}

variable "db_volume_id" {
  description = "Existing EBS volume ID for the DB instance."
  type        = string
  default     = ""
}

variable "redis_volume_id" {
  description = "Existing EBS volume ID for the Redis instance."
  type        = string
  default     = ""
}

variable "app_ebs_volume_size" {
  description = "EBS size (GB) for the app instance."
  type        = number
  default     = 100
}

variable "db_ebs_volume_size" {
  description = "EBS size (GB) for the DB instance."
  type        = number
  default     = 100
}

variable "redis_ebs_volume_size" {
  description = "EBS size (GB) for the Redis instance."
  type        = number
  default     = 100
}

variable "app_ebs_volume_type" {
  description = "EBS volume type for the app instance."
  type        = string
  default     = "gp3"
}

variable "db_ebs_volume_type" {
  description = "EBS volume type for the DB instance."
  type        = string
  default     = "gp3"
}

variable "redis_ebs_volume_type" {
  description = "EBS volume type for the Redis instance."
  type        = string
  default     = "gp3"
}

variable "app_ebs_encrypted" {
  description = "Enable encryption for the app volume."
  type        = bool
  default     = true
}

variable "db_ebs_encrypted" {
  description = "Enable encryption for the DB volume."
  type        = bool
  default     = true
}

variable "redis_ebs_encrypted" {
  description = "Enable encryption for the Redis volume."
  type        = bool
  default     = true
}
