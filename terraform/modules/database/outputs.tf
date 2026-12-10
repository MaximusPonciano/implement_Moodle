# TODO: (Opcional) Exportar ARN da instancia RDS para integracao futura com alarmes CloudWatch.

output "rds_endpoint" {
  description = "Endpoint completo da instancia RDS no formato host:porta."
  value       = aws_db_instance.main.endpoint
}

output "db_host" {
  description = "Hostname do RDS sem porta (ideal para MOODLE_DATABASE_HOST no user_data.sh)."
  value       = aws_db_instance.main.address
}

output "rds_port" {
  description = "Porta de conexao PostgreSQL da instancia RDS."
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "Nome do banco de dados criado no RDS."
  value       = aws_db_instance.main.db_name
}

output "db_username" {
  description = "Usuario master do banco RDS para consumo pelo modulo compute."
  value       = aws_db_instance.main.username
  sensitive   = true
}

output "db_password" {
  description = "Senha master do banco RDS para consumo pelo modulo compute."
  value       = var.db_password
  sensitive   = true
}
