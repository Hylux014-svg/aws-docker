terraform {
  required_version = ">= 1.5.0"
  # S3 remote sate and DynamoDB lock configuration
  backend "s3" {
    bucket         = "my-terraform-state-hugo-2026"
    key            = "dev/ecs-alb-demo.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "terraform-state-locks"
    encrypt        = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.60.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "Cloud-Native-Demo"
      ManagedBy   = "Terraform"
      Environment = "dev"
    }
  }
}


