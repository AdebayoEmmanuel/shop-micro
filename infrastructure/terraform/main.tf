resource "aws_vpc" "shopmicro_vpc" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "shopmicro-vpc"
  }
}

resource "aws_subnet" "shopmicro_subnet_a" {
  vpc_id            = aws_vpc.shopmicro_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "shopmicro-subnet-a"
  }
}

resource "aws_subnet" "shopmicro_subnet_b" {
  vpc_id            = aws_vpc.shopmicro_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.aws_region}b"

  tags = {
    Name = "shopmicro-subnet-b"
  }
}

resource "aws_security_group" "shopmicro_sg" {
  name   = "shopmicro-sg"
  vpc_id = aws_vpc.shopmicro_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "shopmicro_db" {
  identifier             = "shopmicro-db"
  engine                 = "postgres"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  username               = var.db_username
  password               = var.db_password
  db_name                = "shopmicro"
  skip_final_snapshot    = true
  vpc_security_group_ids = [aws_security_group.shopmicro_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.shopmicro_db_subnet_group.name
}

resource "aws_db_subnet_group" "shopmicro_db_subnet_group" {
  name       = "shopmicro-db-subnet-group"
  subnet_ids = [aws_subnet.shopmicro_subnet_a.id, aws_subnet.shopmicro_subnet_b.id]
}

# --- Internet Gateway & Routing (for EC2 public access) ---

resource "aws_internet_gateway" "shopmicro_igw" {
  vpc_id = aws_vpc.shopmicro_vpc.id

  tags = {
    Name = "shopmicro-igw"
  }
}

resource "aws_route_table" "shopmicro_public_rt" {
  vpc_id = aws_vpc.shopmicro_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.shopmicro_igw.id
  }

  tags = {
    Name = "shopmicro-public-rt"
  }
}

resource "aws_route_table_association" "shopmicro_rta_a" {
  subnet_id      = aws_subnet.shopmicro_subnet_a.id
  route_table_id = aws_route_table.shopmicro_public_rt.id
}

# --- EC2 Instance with k3s ---

resource "aws_key_pair" "shopmicro_key" {
  key_name   = "shopmicro-ec2-key"
  public_key = file("~/.ssh/shopmicro-ec2.pub")
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

resource "aws_instance" "shopmicro_k8s" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.medium"
  subnet_id                   = aws_subnet.shopmicro_subnet_a.id
  vpc_security_group_ids      = [aws_security_group.shopmicro_sg.id]
  key_name                    = aws_key_pair.shopmicro_key.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Install k3s (lightweight Kubernetes)
    curl -sfL https://get.k3s.io | sh -s - --write-kubeconfig-mode 644

    # Wait for k3s to be ready
    sleep 30
    export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

    # Create namespace
    kubectl create namespace shopmicro || true

    echo "k3s ready" > /tmp/k3s-status.txt
  EOF

  tags = {
    Name = "shopmicro-k8s-node"
  }
}