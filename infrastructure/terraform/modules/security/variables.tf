variable "vpc_id" {
  description = "The ID of the VPC where security groups will be created."
  type        = string
}

variable "allowed_ips" {
  description = "List of IP addresses allowed to access the services."
  type        = list(string)
}

variable "instance_type" {
  description = "The type of EC2 instance to be used."
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "The name of the key pair to use for SSH access."
  type        = string
}

variable "security_group_name" {
  description = "The name of the security group."
  type        = string
  default     = "shopmicro-security-group"
}