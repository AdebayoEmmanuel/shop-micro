output "db_instance_endpoint" {
  value = aws_db_instance.shopmicro_db.endpoint
}

output "redis_endpoint" {
  value = aws_elasticache_cluster.shopmicro_redis.configuration_endpoint
}

output "s3_bucket_name" {
  value = aws_s3_bucket.shopmicro_bucket.bucket
}