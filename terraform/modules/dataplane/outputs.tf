# TODO

# AJOUT
output "db_endpoint" {
  value = aws_db_instance.this.address
}

output "redis_endpoint" {
  value = var.enable_redis ? aws_elasticache_replication_group.this[0].primary_endpoint_address : null
}
