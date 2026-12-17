resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "wordpress-db-subnet-group"
  subnet_ids = [aws_subnet.private_a_1.id, aws_subnet.private_a_2.id]

  tags = {
    Name = "WordPress DB Subnet Group"
  }
}

resource "aws_db_instance" "mysql" {
  identifier        = "wordpress-db"
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  db_name  = "wordpressdb"
  username = var.db_user
  password = var.db_pass

  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  multi_az                = var.db_multi_az
  publicly_accessible     = false
  storage_encrypted       = true
  backup_retention_period = 1

  # Test environment: no final snapshot is taken on destroy.
  skip_final_snapshot = true
}
