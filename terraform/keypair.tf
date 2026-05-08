# ─── KeyPair ──────────────────────────────────────────────────────────────────
resource "aws_key_pair" "wordpress_key" {
  key_name   = "wordpress-key"
  public_key = file("${path.module}/wordpress-key.pub")

  tags = { Name = "wordpress-key" }
}
