# TODO: (Opcional) Exportar IP privado da EC2 caso seja integrado a um Application Load Balancer futuro.

output "public_ip" {
  description = "Endereco IP publico da instancia EC2 do Moodle."
  value       = aws_instance.moodle.public_ip
}

output "public_dns" {
  description = "DNS publico automatico da instancia EC2 (usado para acessar o Moodle no Learner Lab)."
  value       = aws_instance.moodle.public_dns
}

output "ec2_instance_id" {
  description = "ID da instancia EC2 provisionada."
  value       = aws_instance.moodle.id
}
