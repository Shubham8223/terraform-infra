data "aws_ami" "ubuntu_latest" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-20251015"]
  }
}

resource "aws_instance" "this" {
  ami                    = var.ami_id != "" ? var.ami_id : data.aws_ami.ubuntu_latest.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  key_name               = var.key_name
  vpc_security_group_ids = [var.sg_id]
  iam_instance_profile   = var.instance_profile_name

  user_data = trimspace(var.user_data_script) != "" ? var.user_data_script : null

  dynamic "root_block_device" {
    for_each = var.ami_id == "" ? [1] : []

    content {
      volume_type           = var.root_volume_type
      volume_size           = var.root_volume_size
      delete_on_termination = true
      encrypted             = var.root_encrypted

      tags = {
        Name    = "${var.instance_name}-root-volume"
        prod_db = "False"
      }
    }
  }

  tags = { 
    Name = var.instance_name
    prod_db = "False"
  }
}
