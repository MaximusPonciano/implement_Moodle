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
