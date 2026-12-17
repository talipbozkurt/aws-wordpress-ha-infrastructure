# ─── KeyPair ──────────────────────────────────────────────────────────────────
# The key is not kept in the repository; create it with the ssh-keygen command in the README.
resource "aws_key_pair" "wordpress_key" {
  key_name   = "wordpress-key"
  public_key = file(var.public_key_path)

  tags = { Name = "wordpress-key" }
}
