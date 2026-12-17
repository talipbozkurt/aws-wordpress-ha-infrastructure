# ─── EC2 rolü ─────────────────────────────────────────────────────────────────
# SSH portu açmadan Session Manager ile bağlanmak, logları CloudWatch'a göndermek
# ve veritabanı şifresini Parameter Store'dan okumak için.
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

# Şifre user_data içine yazılmaz; sunucu açılışta buradan okur.
resource "aws_ssm_parameter" "db_password" {
  name  = "/wordpress/db_password"
  type  = "SecureString"
  value = var.db_pass
}
