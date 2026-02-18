variable "aws_region" { type = string }
variable "env_name"   { type = string }

variable "vpc_cidr" { type = string }
variable "azs"      { type = list(string) }

variable "public_subnet_cidrs"  { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

variable "instance_type"    { type = string }
variable "desired_capacity" { type = number }

variable "allowed_ingress_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}
