#variables
variable "ecs_cluster_name" {
  description = "ECS cluster name"
  type        = string
  default     = "demo-ecs-cluster"
}

variable "ecs_service_name" {
  description = "ECS container service name"
  type        = string
  default     = "demo-app-service"
}

variable "container_image" {
  description = "runing Docker mirro path）"
  type        = string
  default     = "public.ecr.aws/aws-containers/ecsdemo-frontend:776fd50"
}

module "ecs" {
  source  = "terraform-aws-modules/ecs/aws"
  version = "~> 7.6.0"

  cluster_name = var.ecs_cluster_name

  # Cluster capacity providers
  cluster_capacity_providers = ["FARGATE", "FARGATE_SPOT"]
  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 100
      base   = 1
    }
  }

  services = {
    (var.ecs_service_name) = {
      cpu    = 256
      memory = 512

      # Container definition(s)
      container_definitions = {

        ecs-sample = {
          cpu       = 256
          memory    = 512
          essential = true
          image     = var.container_image
          port_mappings = [
            {
              name          = "app"
              containerPort = var.app_port
              protocol      = "tcp"
            }
          ]
        }
      }
      desired_count = 2
      # Auto Scaling
      enable_autoscaling = true
      min_capacity       = 2
      max_capacity       = 10
      # auto scale policy base on CPU in using 
      scaling_policies = {
        cpu = {
          policy_type = "TargetTrackingScaling"
          target_tracking_scaling_policy_configuration = {
            predefined_metric_specification = {
              predefined_metric_type = "ECSServiceAverageCPUUtilization"
            }
            target_value       = 70.0
            scale_in_cooldown  = 300
            scale_out_cooldown = 60
          }
        }

        # auto scale policy base on memery in using 
        memory = {
          policy_type = "TargetTrackingScaling"
          target_tracking_scaling_policy_configuration = {
            predefined_metric_specification = {
              predefined_metric_type = "ECSServiceAverageMemoryUtilization"
            }
            target_value       = 80.0
            scale_in_cooldown  = 300
            scale_out_cooldown = 60
          }
        }
      }

      # Example image used requires access to write to root filesystem
      load_balancer = {
        service = {
          target_group_arn = module.alb.target_groups["esc_app"].arn
          container_name   = "ecs-sample"
          container_port   = var.app_port
        }
      }

      subnet_ids = module.vpc.private_subnets

      security_group_ingress_rules = {
        alb = {
          description                  = "Allow HTTP from ALB"
          from_port                    = var.app_port
          to_port                      = var.app_port
          ip_protocol                  = "tcp"
          referenced_security_group_id = module.alb.security_group_id
        }
      }
      security_group_egress_rules = {
        all = {
          ip_protocol = "-1"
          cidr_ipv4   = "0.0.0.0/0"
        }
      }
    }
  }

  tags = {
    Environment = "Development"
    Project     = "Example"
  }
}



#output
output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}

output "ecs_cluster_arn" {
  description = "ECS cluster ARN"
  value       = module.ecs.cluster_arn
}

output "ecs_service_name" {
  description = "ECS service"
  value       = var.ecs_service_name
}