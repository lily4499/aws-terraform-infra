module "network" {
  source = "../../modules/network"

  name                 = var.env_name
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
}

module "alb" {
  source = "../../modules/alb"

  name                  = var.env_name
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  allowed_ingress_cidrs = var.allowed_ingress_cidrs

  target_port       = 80
  health_check_path = "/"
}

module "compute" {
  source = "../../modules/compute"

  name               = var.env_name
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids

  alb_sg_id        = module.alb.alb_sg_id
  target_group_arn = module.alb.target_group_arn

  instance_type     = var.instance_type
  desired_capacity  = var.desired_capacity
  min_size          = 2
  max_size          = 4
  app_port          = 80
}
