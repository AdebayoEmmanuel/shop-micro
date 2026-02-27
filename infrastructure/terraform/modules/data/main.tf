resource "aws_db_instance" "postgres" {
  allocated_storage    = 20
  storage_type       = "gp2"
  engine            = "postgres"
  engine_version     = "16"
  instance_class     = "db.t3.micro"
  identifier         = "shopmicro-postgres"
  username           = var.db_username
  password           = var.db_password
  db_name            = var.db_name
  skip_final_snapshot = true
  publicly_accessible = false

  tags = {
    Name = "ShopMicro PostgreSQL"
  }
}

resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "shopmicro-redis"
  engine              = "redis"
  node_type           = "cache.t3.micro"
  num_cache_nodes     = 1
  parameter_group_name = "default.redis7"

  tags = {
    Name = "ShopMicro Redis"
  }
}