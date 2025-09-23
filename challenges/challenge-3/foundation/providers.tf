# Backend configuration will be added during the challenge
# Start with local backend, then migrate to S3

terraform {
  required_version = ">= 1.5"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.1"
    }
  }
  
  # Initial local backend - will be migrated to S3
  # backend "s3" {
  #   # Configuration will be added during migration
  # }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "terraform-pro-challenge-3"
      Layer       = "foundation"
      ManagedBy   = "Terraform"
    }
  }
}