aws_region = "us-east-1"
env_name   = "prod"

vpc_cidr = "10.20.0.0/16"
azs      = ["us-east-1a", "us-east-1b"]

public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
private_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]

enable_nat_gateway = true

instance_type    = "t3.small"
desired_capacity = 2

allowed_ingress_cidrs = ["0.0.0.0/0"]
