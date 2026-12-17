# ─── VPC A Subnets ───────────────────────────────────────────────────────────
resource "aws_subnet" "public_a_1" {
  vpc_id            = aws_vpc.vpc_a.id
  cidr_block        = "10.100.1.0/24"
  availability_zone = "eu-west-1a"
  tags = { Name = "VPCA-Public-1a" }
}

resource "aws_subnet" "public_a_2" {
  vpc_id            = aws_vpc.vpc_a.id
  cidr_block        = "10.100.2.0/24"
  availability_zone = "eu-west-1b"
  tags = { Name = "VPCA-Public-1b" }
}

resource "aws_subnet" "private_a_1" {
  vpc_id            = aws_vpc.vpc_a.id
  cidr_block        = "10.100.3.0/24"
  availability_zone = "eu-west-1a"
  tags = { Name = "VPCA-Private-1a" }
}

resource "aws_subnet" "private_a_2" {
  vpc_id            = aws_vpc.vpc_a.id
  cidr_block        = "10.100.4.0/24"
  availability_zone = "eu-west-1b"
  tags = { Name = "VPCA-Private-1b" }
}

# ─── VPC B Subnets ───────────────────────────────────────────────────────────
resource "aws_subnet" "public_b_1" {
  vpc_id            = aws_vpc.vpc_b.id
  cidr_block        = "10.200.1.0/24"
  availability_zone = "eu-west-1a"
  tags = { Name = "VPCB-Public-1a" }
}

resource "aws_subnet" "public_b_2" {
  vpc_id            = aws_vpc.vpc_b.id
  cidr_block        = "10.200.2.0/24"
  availability_zone = "eu-west-1b"
  tags = { Name = "VPCB-Public-1b" }
}

resource "aws_subnet" "private_b_1" {
  vpc_id            = aws_vpc.vpc_b.id
  cidr_block        = "10.200.3.0/24"
  availability_zone = "eu-west-1a"
  tags = { Name = "VPCB-Private-1a" }
}

resource "aws_subnet" "private_b_2" {
  vpc_id            = aws_vpc.vpc_b.id
  cidr_block        = "10.200.4.0/24"
  availability_zone = "eu-west-1b"
  tags = { Name = "VPCB-Private-1b" }
}

# ─── Internet Gateways ────────────────────────────────────────────────────────
resource "aws_internet_gateway" "igw_a" {
  vpc_id = aws_vpc.vpc_a.id
  tags = { Name = "IGW-VPCA" }
}

resource "aws_internet_gateway" "igw_b" {
  vpc_id = aws_vpc.vpc_b.id
  tags = { Name = "IGW-VPCB" }
}

# ─── Route Tables ─────────────────────────────────────────────────────────────
resource "aws_route_table" "public_rt_a" {
  vpc_id = aws_vpc.vpc_a.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_a.id
  }
  route {
    cidr_block                = aws_vpc.vpc_b.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
  }
  tags = { Name = "VPCA-Public-RT" }
}

resource "aws_route_table_association" "public_a_1" {
  subnet_id      = aws_subnet.public_a_1.id
  route_table_id = aws_route_table.public_rt_a.id
}

resource "aws_route_table_association" "public_a_2" {
  subnet_id      = aws_subnet.public_a_2.id
  route_table_id = aws_route_table.public_rt_a.id
}

resource "aws_route_table" "public_rt_b" {
  vpc_id = aws_vpc.vpc_b.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_b.id
  }
  route {
    cidr_block                = aws_vpc.vpc_a.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
  }
  tags = { Name = "VPCB-Public-RT" }
}

resource "aws_route_table_association" "public_b_1" {
  subnet_id      = aws_subnet.public_b_1.id
  route_table_id = aws_route_table.public_rt_b.id
}

resource "aws_route_table_association" "public_b_2" {
  subnet_id      = aws_subnet.public_b_2.id
  route_table_id = aws_route_table.public_rt_b.id
}

# ─── NAT (VPC A) ──────────────────────────────────────────────────────────────
# Özel alt ağlardaki sunucuların paket indirebilmesi için. Maliyet nedeniyle tek NAT
# kullanılır; üretimde her AZ için bir tane gerekir.
resource "aws_eip" "nat" {
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw_a]

  tags = { Name = "VPCA-NAT-EIP" }
}

resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_a_1.id
  depends_on    = [aws_internet_gateway.igw_a]

  tags = { Name = "VPCA-NAT" }
}

resource "aws_route_table" "private_rt_a" {
  vpc_id = aws_vpc.vpc_a.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_a.id
  }
  route {
    cidr_block                = aws_vpc.vpc_b.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
  }
  tags = { Name = "VPCA-Private-RT" }
}

resource "aws_route_table_association" "private_a_1" {
  subnet_id      = aws_subnet.private_a_1.id
  route_table_id = aws_route_table.private_rt_a.id
}

resource "aws_route_table_association" "private_a_2" {
  subnet_id      = aws_subnet.private_a_2.id
  route_table_id = aws_route_table.private_rt_a.id
}
