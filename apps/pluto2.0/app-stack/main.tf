# =============================================================
# APP INSTANCE
# =============================================================

# IAM Role
module "app_iam_role" {
  source                 = "../../../modules/iam_role"
  role_name              = var.app_role_name
  additional_policy_arns = var.app_additional_policy_arns
  create_role            = var.app_instance_profile_name == "" ? true : false
}

# Security Group
module "app_security_group" {
  source    = "../../../modules/security_group"
  sg_name   = var.app_sg_name
  vpc_id    = var.app_vpc_id
  create_sg = var.app_sg_id == "" ? true : false
}

# EC2 Instance
module "app_ec2" {
  source = "../../../modules/ec2"

  ami_id                = var.app_ami_id
  instance_type         = var.app_instance_type
  subnet_id             = var.app_subnet_id
  key_name              = var.app_key_name
  sg_id                 = var.app_sg_id != "" ? var.app_sg_id : module.app_security_group.sg_id
  instance_profile_name = var.app_instance_profile_name != "" ? var.app_instance_profile_name : module.app_iam_role.instance_profile_name
  role_name             = var.app_role_name

  root_volume_size      = var.app_root_volume_size
  root_volume_type      = var.app_root_volume_type
  root_encrypted        = var.app_root_encrypted

  user_data_script = templatefile("./app_user_data_wrapper.sh.tpl", {
    cloudwatch_script = file("../../../scripts/setup_cloudwatch.sh")
    ebs_script        = file("../../../scripts/setup_ebs_safe.sh")
    docker_script     = file("../../../scripts/setup_docker.sh")
  })

  instance_name = var.app_instance_name
}


# =============================================================
# DB INSTANCE
# =============================================================

module "db_iam_role" {
  source                 = "../../../modules/iam_role"
  role_name              = var.db_role_name
  additional_policy_arns = var.db_additional_policy_arns
  create_role            = var.db_instance_profile_name == "" ? true : false
}

module "db_security_group" {
  source    = "../../../modules/security_group"
  sg_name   = var.db_sg_name
  vpc_id    = var.db_vpc_id
  create_sg = var.db_sg_id == "" ? true : false
}

module "db_ec2" {
  source = "../../../modules/ec2"

  ami_id                = var.db_ami_id
  instance_type         = var.db_instance_type
  subnet_id             = var.db_subnet_id
  key_name              = var.db_key_name
  sg_id                 = var.db_sg_id != "" ? var.db_sg_id : module.db_security_group.sg_id
  instance_profile_name = var.db_instance_profile_name != "" ? var.db_instance_profile_name : module.db_iam_role.instance_profile_name
  role_name             = var.db_role_name

  root_volume_size      = var.db_root_volume_size
  root_volume_type      = var.db_root_volume_type
  root_encrypted        = var.db_root_encrypted

  user_data_script = templatefile("./db_user_data_wrapper.sh.tpl", {
    cloudwatch_script     = file("../../../scripts/setup_cloudwatch.sh")
    mysql_script          = file("../../../scripts/setup_mysql.sh.tpl")
    mongodb_script        = file("../../../scripts/setup_mongodb.sh.tpl")
    ebs_script            = file("../../../scripts/setup_ebs_safe.sh")

    mysql_root_pass       = var.db_mysql_root_pass
    mysql_pluto_ops_pass  = var.db_mysql_pluto_ops_pass
    mysql_db_name         = var.db_mysql_db_name

    mongo_root_pass       = var.db_mongo_root_pass
    mongo_db1_pass        = var.db_mongo_db1_pass
    mongo_db2_pass        = var.db_mongo_db2_pass
  })

  instance_name = var.db_instance_name
}

module "db_ebs_data" {
  source        = "../../../modules/ebs"
  instance_id   = module.db_ec2.instance_id
  volume_size   = var.db_ebs_volume_size
  instance_name = var.db_instance_name
  volume_type   = var.db_ebs_volume_type
  encrypted     = var.db_ebs_encrypted
  count         = var.db_volume_id == "" ? 1 : 0
}

resource "aws_volume_attachment" "db_existing_ebs" {
  count        = var.db_volume_id != "" ? 1 : 0
  device_name  = "/dev/sdf"
  instance_id  = module.db_ec2.instance_id
  volume_id    = var.db_volume_id
  force_detach = true
}

# =============================================================
# REDIS INSTANCE
# =============================================================

module "redis_iam_role" {
  source                 = "../../../modules/iam_role"
  role_name              = var.redis_role_name
  additional_policy_arns = var.redis_additional_policy_arns
  create_role            = var.redis_instance_profile_name == "" ? true : false
}

module "redis_security_group" {
  source    = "../../../modules/security_group"
  sg_name   = var.redis_sg_name
  vpc_id    = var.redis_vpc_id
  create_sg = var.redis_sg_id == "" ? true : false
}

module "redis_ec2" {
  source = "../../../modules/ec2"

  ami_id                = var.redis_ami_id
  instance_type         = var.redis_instance_type
  subnet_id             = var.redis_subnet_id
  key_name              = var.redis_key_name
  sg_id                 = var.redis_sg_id != "" ? var.redis_sg_id : module.redis_security_group.sg_id
  instance_profile_name = var.redis_instance_profile_name != "" ? var.redis_instance_profile_name : module.redis_iam_role.instance_profile_name
  role_name             = var.redis_role_name

  root_volume_size      = var.redis_root_volume_size
  root_volume_type      = var.redis_root_volume_type
  root_encrypted        = var.redis_root_encrypted

  user_data_script = templatefile("./redis_user_data_wrapper.sh.tpl", {
    cloudwatch_script = file("../../../scripts/setup_cloudwatch.sh")
    redis_script      = file("../../../scripts/setup_redis.sh.tpl")
    ebs_script        = file("../../../scripts/setup_ebs_safe.sh")

    redis_cache_pass  = var.redis_redis_cache_pass
    redis_queue_pass  = var.redis_redis_queue_pass
  })

  instance_name = var.redis_instance_name
}

module "redis_ebs_data" {
  source        = "../../../modules/ebs"
  instance_id   = module.redis_ec2.instance_id
  volume_size   = var.redis_ebs_volume_size
  instance_name = var.redis_instance_name
  volume_type   = var.redis_ebs_volume_type
  encrypted     = var.redis_ebs_encrypted
  count         = var.redis_volume_id == "" ? 1 : 0
}

resource "aws_volume_attachment" "redis_existing_ebs" {
  count        = var.redis_volume_id != "" ? 1 : 0
  device_name  = "/dev/sdf"
  instance_id  = module.redis_ec2.instance_id
  volume_id    = var.redis_volume_id
  force_detach = true
}
