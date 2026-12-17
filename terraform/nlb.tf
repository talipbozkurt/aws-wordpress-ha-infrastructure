# ─── NLB ─────────────────────────────────────────────────────────────────────
resource "aws_lb" "nlb" {
  name               = "wordpress-nlb"
  internal           = false
  load_balancer_type = "network"
  security_groups    = [aws_security_group.nlb_sg.id]

  subnet_mapping {
    subnet_id = aws_subnet.public_a_1.id
  }

  subnet_mapping {
    subnet_id = aws_subnet.public_a_2.id
  }

  tags = { Name = "wordpress-nlb" }
}

# ─── Target Group ─────────────────────────────────────────────────────────────
resource "aws_lb_target_group" "tg" {
  name     = "wordpress-tg"
  port     = 80
  protocol = "TCP"
  vpc_id   = aws_vpc.vpc_a.id

  health_check {
    protocol            = "HTTP"
    path                = "/wp-includes/images/blank.gif" # static file that does not touch the database
    port                = "traffic-port"
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = { Name = "wordpress-tg" }
}

# ─── NLB Listener ─────────────────────────────────────────────────────────────
resource "aws_lb_listener" "nlb_listener" {
  load_balancer_arn = aws_lb.nlb.arn
  port              = 80
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}
