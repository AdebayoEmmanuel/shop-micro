output "db_instance_endpoint" {
  description = "The endpoint of the RDS PostgreSQL instance"
  value       = aws_db_instance.shopmicro_db.endpoint
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.shopmicro_vpc.id
}

output "subnet_ids" {
  description = "The IDs of the subnets"
  value       = [aws_subnet.shopmicro_subnet_a.id, aws_subnet.shopmicro_subnet_b.id]
}

output "security_group_id" {
  description = "The ID of the security group"
  value       = aws_security_group.shopmicro_sg.id
}

output "ec2_public_ip" {
  description = "The public IP of the EC2 k8s node"
  value       = aws_instance.shopmicro_k8s.public_ip
}

output "ec2_public_dns" {
  description = "The public DNS of the EC2 k8s node"
  value       = aws_instance.shopmicro_k8s.public_dns
}

output "ssh_command" {
  description = "SSH command to connect to EC2"
  value       = "ssh -i ~/.ssh/shopmicro-ec2 ec2-user@${aws_instance.shopmicro_k8s.public_ip}"
}