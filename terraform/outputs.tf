# TODO: (Opcional) Adicionar outputs de DNS/IP da EC2 e endpoint do RDS nas proximas fases.

output "vpc_id" {
  description = "ID da VPC principal do Moodle."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs das subnets publicas provisionadas em AZs distintas."
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas provisionadas em AZs distintas."
  value       = module.networking.private_subnet_ids
}

output "sg_app_id" {
  description = "ID do Security Group sg-app (EC2)."
  value       = module.networking.sg_app_id
}

output "sg_db_id" {
  description = "ID do Security Group sg-db (RDS)."
  value       = module.networking.sg_db_id
}

output "rds_endpoint" {
  description = "Endpoint completo da instancia RDS PostgreSQL (host:porta)."
  value       = module.database.rds_endpoint
}

output "rds_host" {
  description = "Hostname privado da instancia RDS PostgreSQL (sem porta)."
  value       = module.database.db_host
}

output "rds_port" {
  description = "Porta de conexao da instancia RDS PostgreSQL."
  value       = module.database.rds_port
}

output "ec2_public_dns" {
  description = "DNS publico da instancia EC2 do Moodle (use http://<ec2_public_dns>)."
  value       = module.compute.public_dns
}

output "ec2_public_ip" {
  description = "Endereco IP publico da instancia EC2 do Moodle."
  value       = module.compute.public_ip
}

output "ec2_instance_id" {
  description = "ID da instancia EC2 provisionada."
  value       = module.compute.ec2_instance_id
}
