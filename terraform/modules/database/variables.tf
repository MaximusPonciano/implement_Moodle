# TODO: (Opcional) Adicionar validacao de complexidade minima para db_password em producao.

variable "project_name" {
  type        = string
  description = "Prefixo de nomenclatura aplicado aos recursos do banco de dados."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Lista de IDs das subnets privadas em pelo menos 2 AZs para o DB Subnet Group."

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "O aws_db_subnet_group exige pelo menos 2 subnets privadas em AZs distintas."
  }
}

variable "sg_db_id" {
  type        = string
  description = "ID do Security Group sg-db que restringe acesso na porta 5432 exclusivamente ao sg-app."
}

variable "db_name" {
  type        = string
  default     = "moodle"
  description = "Nome do banco de dados inicial criado na instancia RDS PostgreSQL."
}

variable "db_instance_class" {
  type        = string
  default     = "db.t3.micro"
  description = "Classe da instancia RDS (padrao economico para AWS Academy Learner Lab: db.t3.micro)."
}

variable "db_allocated_storage" {
  type        = number
  default     = 20
  description = "Tamanho inicial de armazenamento em GB alocado para o RDS."
}

variable "db_username" {
  type        = string
  sensitive   = true
  description = "Usuario master do banco de dados RDS PostgreSQL (sensivel — fornecer via terraform.tfvars)."
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "Senha master do banco de dados RDS PostgreSQL (sensivel — fornecer senha forte via terraform.tfvars)."
}
