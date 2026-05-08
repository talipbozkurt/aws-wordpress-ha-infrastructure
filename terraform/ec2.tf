resource "aws_instance" "wordpress" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.micro"

  subnet_id              = aws_subnet.private_a_1.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = file("${path.module}/userdata/wordpress.sh")

  tags = {
    Name = "wordpress-ec2"
  }
}