resource "aws_efs_file_system" "efs" {
  encrypted = true

  tags = {
    Name = "wordpress-efs"
  }
}

# Instances in each AZ use the mount target in their own AZ.
resource "aws_efs_mount_target" "mt" {
  file_system_id  = aws_efs_file_system.efs.id
  subnet_id       = aws_subnet.private_a_1.id
  security_groups = [aws_security_group.nfs_sg.id]
}

resource "aws_efs_mount_target" "mt_2" {
  file_system_id  = aws_efs_file_system.efs.id
  subnet_id       = aws_subnet.private_a_2.id
  security_groups = [aws_security_group.nfs_sg.id]
}
