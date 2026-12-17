output "wordpress_url" {
  value = "http://${aws_lb.nlb.dns_name}"
}

output "vpc_a_id" {
  value = aws_vpc.vpc_a.id
}

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "efs_id" {
  value = aws_efs_file_system.efs.id
}

output "asg_name" {
  value = aws_autoscaling_group.asg.name
}
