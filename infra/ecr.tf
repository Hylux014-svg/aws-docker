#variables
variable "repository_name" {
  description = "The name of the repository to create."
  type        = string
  default     = "my-demo-app:latest"
}
variable "image_tag_mutability" {
  description = "The tag of the image to use."
  type        = string
  default     = "MUTABLE"
}
variable "environment" {
  description = "The environment for the application."
  type        = string
  default     = "dev"
}



module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "~> 3.0"

  repository_name = var.repository_name

  repository_image_tag_mutability = var.image_tag_mutability
  repository_image_scan_on_push   = true

  repository_force_delete = true

  repository_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Keep last 30 images",
        selection = {
          tagStatus     = "tagged",
          tagPrefixList = ["v"],
          countType     = "imageCountMoreThan",
          countNumber   = 30
        },
        action = {
          type = "expire"
        }
      }
    ]
  })

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}


#output
output "repository_url" {
  description = "ecr resipotory url"
  value       = "module.ecr.resipotory_url"
}
output "repository_arn" {
  description = "ecr resipotory arn"
  value       = "module.ecr.resipotory_arn"
}