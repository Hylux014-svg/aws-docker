#variables
variable "alb_name" {
  description = "Application Load Balancer name"
  type        = string
  default     = "demo-app-alb"
}

variable "app_port" {
  description = "internal exposed port"
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "container health check route path"
  type        = string
  default     = "/health"
}



module "alb" {
  source = "terraform-aws-modules/alb/aws"

  name                       = "my-alb"
  vpc_id                     = module.vpc.vpc_id
  subnets                    = module.vpc.public_subnets
  enable_deletion_protection = false

  # Security Group
  security_group_ingress_rules = {
    all_http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      description = "HTTP web traffic"
      cidr_ipv4   = "0.0.0.0/0"
    }

  }
  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = var.vpc_cidr
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "ecs_app"
      }
    }
  }

  target_groups = {
    ecs_app = {
      name_prefix       = "app-"
      protocol          = "HTTP"
      port              = var.app_port
      target_type       = "ip"
      create_attachment = false

      #health check
      health_check = {
        enabled             = true
        path                = var.health_check_path
        matcher             = "200"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 3
      }
    }
  }


  tags = {
    Environment = "Development"
    Project     = "Example"
  }
}



#output
output "alb_dns_name" {
  description = "ALB dns"
  value       = module.alb.dns_name
}

output "alb_security_group_id" {
  description = "ALB sg id"
  value       = module.alb.security_group_id
}

output "alb_target_group_arn" {
  description = "ALB tg arn"
  value       = module.alb.target_groups["ecs_app"].arn
}

