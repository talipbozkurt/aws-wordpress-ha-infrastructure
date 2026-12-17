resource "aws_launch_template" "lt" {
  name_prefix            = "wordpress-lt-"
  image_id               = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  update_default_version = true

  iam_instance_profile {
    name = aws_iam_instance_profile.wordpress.name
  }

  # IMDSv2 only
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  user_data = base64encode(templatefile("${path.module}/scripts/wordpress.sh", {
    region            = data.aws_region.current.name
    efs_id            = aws_efs_file_system.efs.id
    db_host           = aws_db_instance.mysql.address
    db_name           = aws_db_instance.mysql.db_name
    db_user           = var.db_user
    db_password_param = aws_ssm_parameter.db_password.name
    log_group         = aws_cloudwatch_log_group.wordpress_logs.name
  }))

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "wordpress-asg" }
  }
}

resource "aws_autoscaling_group" "asg" {
  name_prefix      = "wordpress-asg-"
  desired_capacity = 2
  max_size         = 4
  min_size         = 2

  vpc_zone_identifier = [
    aws_subnet.private_a_1.id,
    aws_subnet.private_a_2.id
  ]

  # This attaches the instances to the load balancer.
  target_group_arns         = [aws_lb_target_group.tg.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 600

  launch_template {
    id      = aws_launch_template.lt.id
    version = aws_launch_template.lt.latest_version
  }

  # The boot script needs internet access, EFS and the password.
  depends_on = [
    aws_efs_mount_target.mt,
    aws_efs_mount_target.mt_2,
    aws_route_table_association.private_a_1,
    aws_route_table_association.private_a_2,
    aws_iam_role_policy.read_db_password,
    aws_iam_role_policy_attachment.ssm,
    aws_iam_role_policy_attachment.cloudwatch_agent
  ]
}

# Adds instances when average CPU goes above 60% and removes them when it drops.
resource "aws_autoscaling_policy" "cpu" {
  name                   = "wordpress-cpu-60"
  autoscaling_group_name = aws_autoscaling_group.asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    target_value = 60

    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
  }
}
