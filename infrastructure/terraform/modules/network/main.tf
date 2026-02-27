resource "aws_vpc" "shopmicro_vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "shopmicro-vpc"
  }
}

resource "aws_subnet" "shopmicro_subnet" {
  count = var.public_subnet_count
  vpc_id = aws_vpc.shopmicro_vpc.id
  cidr_block = element(var.public_subnet_cidrs, count.index)
  availability_zone = element(var.availability_zones, count.index)

  tags = {
    Name = "shopmicro-public-subnet-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "shopmicro_igw" {
  vpc_id = aws_vpc.shopmicro_vpc.id

  tags = {
    Name = "shopmicro-igw"
  }
}

resource "aws_route_table" "shopmicro_route_table" {
  vpc_id = aws_vpc.shopmicro_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.shopmicro_igw.id
  }

  tags = {
    Name = "shopmicro-route-table"
  }
}

resource "aws_route_table_association" "shopmicro_route_table_association" {
  count = var.public_subnet_count
  subnet_id = aws_subnet.shopmicro_subnet[count.index].id
  route_table_id = aws_route_table.shopmicro_route_table.id
}