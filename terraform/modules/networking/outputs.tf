# TODO: (Opcional) Exportar IDs do Internet Gateway e da Route Table se forem consumidos por outros modulos.

output "vpc_id" {
  description = "ID da VPC principal provisionada."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Lista de IDs das subnets publicas."
  value       = aws_subnet.public[*].id
}

output "public_subnet_id" {
  description = "ID da primeira subnet publica (conveniencia para instancia EC2 unica)."
  value       = aws_subnet.public[0].id
}

output "private_subnet_ids" {
  description = "Lista de IDs das subnets privadas (usadas no DB Subnet Group do RDS)."
  value       = aws_subnet.private[*].id
}

output "sg_app_id" {
  description = "ID do Security Group sg-app (EC2)."
  value       = aws_security_group.app.id
}

output "sg_db_id" {
  description = "ID do Security Group sg-db (RDS)."
  value       = aws_security_group.db.id
}
