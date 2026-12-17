# ─── EC2 role ─────────────────────────────────────────────────────────────────
# Lets the instances accept Session Manager connections without an open SSH port,
# send logs to CloudWatch and read the database password from Parameter Store.
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "wordpress" {
  name_prefix        = "wordpress-ec2-"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.wordpress.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.wordpress.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

data "aws_iam_policy_document" "read_db_password" {
  statement {
    actions   = ["ssm:GetParameter"]
    resources = [aws_ssm_parameter.db_password.arn]
  }
}

resource "aws_iam_role_policy" "read_db_password" {
  name   = "read-db-password"
  role   = aws_iam_role.wordpress.id
  policy = data.aws_iam_policy_document.read_db_password.json
}

resource "aws_iam_instance_profile" "wordpress" {
  name_prefix = "wordpress-ec2-"
  role        = aws_iam_role.wordpress.name
}

# The password is not written to user_data; the instance reads it from here at boot.
resource "aws_ssm_parameter" "db_password" {
  name  = "/wordpress/db_password"
  type  = "SecureString"
  value = var.db_pass
}
