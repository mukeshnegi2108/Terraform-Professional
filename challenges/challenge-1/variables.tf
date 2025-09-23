variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "web-app"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "bucket_names" {
  description = "List of S3 bucket suffixes"
  type        = list(string)
  default     = ["logs", "assets", "backups"]
}

variable "user_count" {
  description = "Number of IAM users to create"
  type        = number
  default     = 2
  
  validation {
    condition     = var.user_count >= 1 && var.user_count <= 5
    error_message = "User count must be between 1 and 5."
  }
}