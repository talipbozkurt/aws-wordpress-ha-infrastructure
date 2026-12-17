resource "aws_route53_zone" "private" {
  name = "proje.local"

  vpc {
    vpc_id = aws_vpc.vpc_a.id
  }

  vpc {
    vpc_id = aws_vpc.vpc_b.id
  }
}

resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "www.proje.local"
  type    = "A"

  alias {
    name                   = aws_lb.nlb.dns_name
    zone_id                = aws_lb.nlb.zone_id
    evaluate_target_health = true
  }
}
