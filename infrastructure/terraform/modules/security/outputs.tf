output "security_group_id" {
  value = aws_security_group.shopmicro_sg.id
}

output "security_group_egress" {
  value = aws_security_group.shopmicro_sg.egress
}

output "security_group_ingress" {
  value = aws_security_group.shopmicro_sg.ingress
}