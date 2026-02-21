# Conditional IAM role creation
resource "aws_iam_role" "this" {
  count = var.create_role ? 1 : 0

  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
      Effect    = "Allow"
    }]
  })
}

# Attach default policies only if created
resource "aws_iam_role_policy_attachment" "ssm" {
  count      = var.create_role ? 1 : 0
  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cw" {
  count      = var.create_role ? 1 : 0
  role       = aws_iam_role.this[0].name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Attach any extra policies to either the created role or existing role
resource "aws_iam_role_policy_attachment" "extra_policies" {
  for_each   = toset(var.additional_policy_arns)
  role       = var.create_role ? aws_iam_role.this[0].name : var.role_name
  policy_arn = each.value
}

# IAM instance profile
resource "aws_iam_instance_profile" "this" {
  count = var.create_role ? 1 : 0

  name = "${var.role_name}-profile"
  role = aws_iam_role.this[0].name
}

