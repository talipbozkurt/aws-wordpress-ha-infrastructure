# VPC A Security Groups
# Zincir: internet → nlb_sg → ec2_sg → rds_sg / nfs_sg
resource "aws_security_group" "nlb_sg" {
  name   = "NLBSecGroup"
  vpc_id = aws_vpc.vpc_a.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.vpc_a.cidr_block]
  }

  tags = { Name = "NLBSecGroup" }
}

resource "aws_security_group" "ec2_sg" {
  name   = "Ec2SecGroup"
  vpc_id = aws_vpc.vpc_a.id

  # HTTP yalnızca yük dengeleyiciden ve peering üzerinden VPC B'den gelir.
  # SSH portu yok; bağlanmak için Session Manager kullanılır.
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.nlb_sg.id]
    cidr_blocks     = [aws_vpc.vpc_b.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "Ec2SecGroup" }
}

resource "aws_security_group" "nfs_sg" {
  name   = "NFSSecGroup"
  vpc_id = aws_vpc.vpc_a.id

  ingress {
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "NFSSecGroup" }
}

resource "aws_security_group" "rds_sg" {
  name   = "RDSSecGroup"
  vpc_id = aws_vpc.vpc_a.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "RDSSecGroup" }
}

# VPC B Security Groups
resource "aws_security_group" "rdp_sg" {
  name   = "RDPSecGroup"
  vpc_id = aws_vpc.vpc_b.id

  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "RDPSecGroup" }
}
