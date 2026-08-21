#variables
variable "vpc_cidr" {
  description = "VPC CIDR "
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = " ap-southeast-1"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b"]
}

#set vpc module
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "my-vpc"
  cidr = var.vpc_cidr

  azs             = var.availability_zones
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}


#output
output "vpc_id" {
  description = "VPC id"
  value       = module.vpc.vpc_id
}

output "public_subnets" {
  description = "public subnet for alb"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "private subnet for ecs tasks"
  value       = module.vpc.private_subnets
}