# TODO: (Opcional) Adicionar variavel para tamanho do volume EBS raiz conforme crescimento do moodledata.

variable "project_name" {
  type        = string
  description = "Prefixo de nomenclatura aplicado aos recursos de computacao."
}

variable "public_subnet_id" {
  type        = string
  description = "ID da subnet publica onde a instancia EC2 sera provisionada."
}

variable "sg_app_id" {
  type        = string
  description = "ID do Security Group sg-app associado a instancia EC2."
}

variable "ec2_instance_type" {
  type        = string
  default     = "t3.micro"
  description = "Tipo da instancia EC2 para executar Docker + Moodle (padrao da Prova P2: t3.micro)."
}

variable "iam_instance_profile_name" {
  type        = string
  default     = "LabInstanceProfile"
  description = "Nome do IAM Instance Profile pre-existente no AWS Academy Learner Lab (nunca criar IAM role)."
}

variable "ec2_public_key" {
  type        = string
  sensitive   = true
  description = "Conteudo da chave publica SSH no formato OpenSSH (ex.: ssh-rsa AAAA...) usada para criar o aws_key_pair."
}

variable "db_host" {
  type        = string
  description = "Hostname privado da instancia RDS PostgreSQL (sem porta)."
}

variable "db_port" {
  type        = number
  default     = 5432
  description = "Porta de conexao PostgreSQL da instancia RDS."
}

variable "db_name" {
  type        = string
  description = "Nome do banco de dados PostgreSQL no RDS."
}

variable "db_username" {
  type        = string
  sensitive   = true
  description = "Usuario master do banco RDS PostgreSQL (sensivel)."
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "Senha master do banco RDS PostgreSQL (sensivel)."
}
