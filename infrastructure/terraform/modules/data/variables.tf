variable "db_instance_type" {
  description = "The instance type for the PostgreSQL database."
  type        = string
  default     = "db.t3.micro"
}

variable "db_username" {
  description = "The username for the PostgreSQL database."
  type        = string
  default     = "postgres"
}

variable "db_password" {
  description = "The password for the PostgreSQL database."
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "The name of the PostgreSQL database."
  type        = string
  default     = "shopmicro"
}

variable "redis_instance_type" {
  description = "The instance type for the Redis service."
  type        = string
  default     = "cache.t3.micro"
}

variable "redis_password" {
  description = "The password for the Redis service."
  type        = string
  sensitive   = true
}