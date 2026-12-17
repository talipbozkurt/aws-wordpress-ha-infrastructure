# ─── KeyPair ──────────────────────────────────────────────────────────────────
# Anahtar repoda tutulmaz; README'deki ssh-keygen komutuyla üretilir.
resource "aws_key_pair" "wordpress_key" {
  key_name   = "wordpress-key"
  public_key = file(var.public_key_path)

  tags = { Name = "wordpress-key" }
}
