# ─── CloudWatch Log Group ─────────────────────────────────────────────────────
resource "aws_cloudwatch_log_group" "wordpress_logs" {
  name              = "/wordpress/application"
  retention_in_days = 7

  tags = { Name = "wordpress-log-group" }
}

# ─── CloudWatch Dashboard ─────────────────────────────────────────────────────
resource "aws_cloudwatch_dashboard" "wordpress_dashboard" {
  dashboard_name = "WordPress-Infrastructure"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "EC2 CPU Utilization"
          metrics = [["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", aws_autoscaling_group.asg.name]]
          period  = 300
          stat    = "Average"
          view    = "timeSeries"
          region  = data.aws_region.current.name
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "NLB Active Connections"
          metrics = [["AWS/NetworkELB", "ActiveFlowCount", "LoadBalancer", aws_lb.nlb.arn_suffix]]
          period  = 300
          stat    = "Sum"
          view    = "timeSeries"
          region  = data.aws_region.current.name
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "RDS DB Connections"
          metrics = [["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", aws_db_instance.mysql.identifier]]
          period  = 300
          stat    = "Average"
          view    = "timeSeries"
          region  = data.aws_region.current.name
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title   = "EFS Connections"
          metrics = [["AWS/EFS", "ClientConnections", "FileSystemId", aws_efs_file_system.efs.id]]
          period  = 300
          stat    = "Sum"
          view    = "timeSeries"
          region  = data.aws_region.current.name
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6
        properties = {
          title   = "Auto Scaling Group Size"
          metrics = [["AWS/AutoScaling", "GroupInServiceInstances", "AutoScalingGroupName", aws_autoscaling_group.asg.name]]
          period  = 300
          stat    = "Average"
          view    = "timeSeries"
          region  = data.aws_region.current.name
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6
        properties = {
          title   = "RDS Free Storage Space"
          metrics = [["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", aws_db_instance.mysql.identifier]]
          period  = 300
          stat    = "Minimum"
          view    = "timeSeries"
          region  = data.aws_region.current.name
        }
      }
    ]
  })
}
