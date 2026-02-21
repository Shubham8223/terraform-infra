data "aws_instance" "aws_instance_ref" {
  instance_id = var.instance_id
}

resource "aws_ebs_volume" "this" {
  availability_zone = data.aws_instance.aws_instance_ref.availability_zone
  size              = var.volume_size
  type              = var.volume_type
  encrypted         = var.encrypted
  tags = {
    prod_db = "False"
    Name    = "${var.instance_name}-volume"
  }
}

resource "aws_volume_attachment" "this" {
  device_name = "/dev/sdf" 
  instance_id = var.instance_id
  volume_id   = aws_ebs_volume.this.id
  force_detach = true
}