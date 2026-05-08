resource "aws_efs_file_system" "efs" {
  encrypted = true

  tags = {
    Name = "wordpress-efs"
  }
}

resource "aws_efs_mount_target" "mt" {
  file_system_id  = aws_efs_file_system.efs.id
  subnet_id       = aws_subnet.private_a_1.id
  security_groups = [aws_security_group.ec2_sg.id]
}