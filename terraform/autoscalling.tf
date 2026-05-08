resource "aws_launch_template" "lt" {
  name_prefix   = "wordpress-lt"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.micro"

  user_data = filebase64("${path.module}/scripts/wordpress.sh")
}

resource "aws_autoscaling_group" "asg" {
  desired_capacity = 2
  max_size         = 4
  min_size         = 2

  vpc_zone_identifier = [
    aws_subnet.private_a_1.id,
    aws_subnet.private_a_2.id
  ]

  launch_template {
    id      = aws_launch_template.lt.id
    version = "$Latest"
  }
}