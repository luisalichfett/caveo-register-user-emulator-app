output "postgres_container_name" {
  description = "The name of the local Postgres container"
  value       = docker_container.caveodb.name
}

output "postgres_host" {
  description = "Host where PostgreSQL is available (from your machine)"
  value       = "localhost"
}

output "postgres_port" {
  description = "Port exposed for PostgreSQL"
  value       = var.db_port
}

output "postgres_db_name" {
  value       = var.db_name
  description = "Database name"
}

output "postgres_user" {
  value       = var.db_user
  description = "Database user"
}

output "postgres_password" {
  value     = var.db_password
  sensitive = true
}

output "dev_cluster_name" {
  value       = var.dev_cluster_name
  description = "k3d DEV cluster name"
}

output "prod_cluster_name" {
  value       = var.prod_cluster_name
  description = "k3d PROD cluster name"
}

output "dev_ingress_url" {
  value       = "http://localhost:${var.dev_ingress_port}"
  description = "Base URL for DEV ingress (traefik) on host"
}

output "prod_ingress_url" {
  value       = "http://localhost:${var.prod_ingress_port}"
  description = "Base URL for PROD ingress (traefik) on host"
}
