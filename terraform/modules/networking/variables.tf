# TODO: (Opcional) Adicionar validacoes customizadas de blocos CIDR conforme politica de rede.

variable "project_name" {
  type        = string
  description = "Prefixo de nomenclatura aplicado aos recursos de rede."
}

variable "vpc_cidr" {
  type        = string
  description = "Bloco CIDR da VPC principal."
}

variable "availability_zones" {
  type        = list(string)
  description = "Lista de Availability Zones distintas (minimo 2 AZs para subnets publicas e privadas)."

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Informe pelo menos 2 Availability Zones distintas para atender ao DB Subnet Group do RDS."
  }
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Lista de CIDRs para subnets publicas (minimo 2 subnets em AZs distintas)."

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "Informe pelo menos 2 CIDRs de subnets publicas."
  }
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Lista de CIDRs para subnets privadas (minimo 2 subnets em AZs distintas para o RDS)."

  validation {
    condition     = length(var.private_subnet_cidrs) >= 2
    error_message = "Informe pelo menos 2 CIDRs de subnets privadas."
  }
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "CIDR autorizado para acesso SSH (porta 22). AVISO DE SEGURANÇA: evite 0.0.0.0/0 em producao e restrinja ao seu IP publico (/32)."
}
