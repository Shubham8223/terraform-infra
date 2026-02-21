# -----------------------------
# IAM Role for EC2
# -----------------------------
module "iam_role" {
  source                 = "../../../modules/iam_role"
  role_name              = var.role_name
  additional_policy_arns = var.additional_policy_arns
  create_role            = var.instance_profile_name == "" ? true : false
}

# -----------------------------
# Security Group (create if not provided)
# -----------------------------
module "security_group" {
  source    = "../../../modules/security_group"
  sg_name   = var.sg_name
  vpc_id    = var.vpc_id
  create_sg = var.sg_id == "" ? true : false
}

# -----------------------------
# EC2 Instance using module
# -----------------------------
module "ec2" {
  source = "../../../modules/ec2"

  ami_id                = var.ami_id
  instance_type         = var.instance_type
  subnet_id             = var.subnet_id
  key_name              = var.key_name
  sg_id                 = var.sg_id != "" ? var.sg_id : module.security_group.sg_id
  instance_profile_name = var.instance_profile_name != "" ? var.instance_profile_name : module.iam_role.instance_profile_name
  role_name             = var.role_name

  user_data_script = templatefile("./user_data_wrapper.sh.tpl", {
    cloudwatch_script = file("../../../scripts/setup_cloudwatch.sh")
    mysql_script      = file("../../../scripts/setup_mysql.sh.tpl")
    mongodb_script      = file("../../../scripts/setup_mongodb.sh.tpl")
    ebs_script        = file("../../../scripts/setup_ebs_safe.sh")

    mysql_root_pass     = var.mysql_root_pass
    mysql_pluto_ops_pass    = var.mysql_pluto_ops_pass
    mysql_db_name           = var.mysql_db_name
    mongo_root_pass         = var.mongo_root_pass
    mongo_db1_pass          = var.mongo_db1_pass
    mongo_db2_pass          = var.mongo_db2_pass
  })

  instance_name    = var.instance_name 
}

# -----------------------------
# Conditional External EBS
# -----------------------------
module "ebs_data" {
  source        = "../../../modules/ebs"
  instance_id   = module.ec2.instance_id
  volume_size   = var.ebs_volume_size
  instance_name = var.instance_name
  volume_type   = var.ebs_volume_type
  encrypted     = var.ebs_encrypted
  count         = var.volume_id == "" ? 1 : 0
}

resource "aws_volume_attachment" "existing_ebs" {
  count        = var.volume_id != "" ? 1 : 0
  device_name  = "/dev/sdf"
  instance_id  = module.ec2.instance_id
  volume_id    = var.volume_id
  force_detach = true
}

