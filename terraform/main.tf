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

module "database" {
  source = "./modules/database"

  project_name       = var.project_name
  private_subnet_ids = module.networking.private_subnet_ids
  sg_db_id           = module.networking.sg_db_id
  db_name            = var.db_name
  db_instance_class  = var.db_instance_class
  db_username        = var.db_username
  db_password        = var.db_password
}

module "compute" {
  source = "./modules/compute"

  project_name              = var.project_name
  public_subnet_id          = module.networking.public_subnet_id
  sg_app_id                 = module.networking.sg_app_id
  ec2_instance_type         = var.ec2_instance_type
  iam_instance_profile_name = var.iam_instance_profile_name
  ec2_public_key            = var.ec2_public_key
  db_host                   = module.database.db_host
  db_port                   = module.database.rds_port
  db_name                   = module.database.db_name
  db_username               = module.database.db_username
  db_password               = module.database.db_password
}
