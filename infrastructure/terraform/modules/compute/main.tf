resource "aws_instance" "app_server" {
  count         = var.instance_count
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "ShopMicro-App-Server-${count.index + 1}"
  }
}

resource "aws_security_group" "app_sg" {
  name        = "shopmicro-app-sg"
  description = "Allow inbound traffic for ShopMicro application"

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

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "instance_ids" {
  value = aws_instance.app_server[*].id
}

output "public_ips" {
  value = aws_instance.app_server[*].public_ip
}