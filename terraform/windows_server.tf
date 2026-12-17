# ─── Windows Server 2022: client for testing the site from VPC B ──────────────────────────────────────────────
data "aws_ami" "windows_2022" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }
}

resource "aws_instance" "windows_server" {
  ami           = data.aws_ami.windows_2022.id
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.public_b_1.id
  vpc_security_group_ids = [aws_security_group.rdp_sg.id]
  key_name               = aws_key_pair.wordpress_key.key_name

  get_password_data = true

  tags = { Name = "Windows-Server-2022" }
}
