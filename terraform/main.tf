# TODO: (Opcional) Adicionar modulos adicionais de observabilidade (CloudWatch) em producao.

module "networking" {
  source = "./modules/networking"

  project_name         = var.project_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  ssh_allowed_cidr     = var.ssh_allowed_cidr
}
