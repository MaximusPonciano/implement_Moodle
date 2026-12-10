# TODO: (Opcional) Adicionar variáveis extras de tags ou ambiente (dev/prod) se necessário.

variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Região AWS onde os recursos serão provisionados (padrão AWS Academy Learner Lab: us-east-1)."
}

variable "project_name" {
  type        = string
  default     = "moodle-challenge"
  description = "Prefixo padrão usado na nomenclatura e nas tags dos recursos AWS."
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "Bloco CIDR principal da VPC do projeto."
}

variable "availability_zones" {
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
  description = "Lista de pelo menos 2 Availability Zones distintas para alta disponibilidade e DB Subnet Group."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
  description = "Blocos CIDR das subnets públicas distribuídas em Availability Zones distintas."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
  description = "Blocos CIDR das subnets privadas distribuídas em Availability Zones distintas (RDS)."
}

variable "ssh_allowed_cidr" {
  type        = string
  default     = "0.0.0.0/0"
  description = "CIDR autorizado para acesso SSH (porta 22) na EC2. AVISO DE SEGURANÇA: o valor padrão 0.0.0.0/0 permite SSH de qualquer origem; restrinja ao seu próprio IP público (ex.: 203.0.113.10/32) no terraform.tfvars local."
}

variable "db_name" {
  type        = string
  default     = "moodle"
  description = "Nome do banco de dados PostgreSQL criado no RDS."
}

variable "db_instance_class" {
  type        = string
  default     = "db.t3.micro"
  description = "Classe da instancia RDS PostgreSQL (padrao economico para AWS Academy Learner Lab: db.t3.micro)."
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

variable "ec2_instance_type" {
  type        = string
  default     = "t3.micro"
  description = "Tipo da instancia EC2 para executar Docker + Moodle (padrao da Prova P2: t3.micro)."
}

variable "iam_instance_profile_name" {
  type        = string
  default     = "LabInstanceProfile"
  description = "Nome do IAM Instance Profile pre-existente no AWS Academy Learner Lab (confirmado na conta: LabInstanceProfile)."
}

variable "ec2_public_key" {
  type        = string
  sensitive   = true
  description = "Conteudo da chave publica SSH no formato OpenSSH (ex.: ssh-rsa AAAA...) usada para criar o aws_key_pair."
}
