variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
  
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.aws_region))
    error_message = "AWS region must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environments" {
  description = "Complex nested structure defining all environments"
  type = map(object({
    vpc_cidr = string
    subnets = object({
      public  = list(string)
      private = list(string)
    })
    instances = map(object({
      type  = string
      count = number
    }))
    security_rules = list(object({
      port        = number
      protocol    = string
      cidr_blocks = list(string)
      description = string
      enabled     = bool
    }))
    features = object({
      enable_nat_gateway     = bool
      enable_vpn_gateway     = bool
      enable_bastion_host    = bool
      enable_monitoring      = bool
      enable_backup          = bool
    })
    tags = map(string)
  }))
  
  default = {
    dev = {
      vpc_cidr = "10.0.0.0/16"
      subnets = {
        public  = ["10.0.1.0/24", "10.0.2.0/24"]
        private = ["10.0.10.0/24", "10.0.20.0/24"]
      }
      instances = {
        web = { type = "t3.micro", count = 2 }
        app = { type = "t3.small", count = 1 }
        db  = { type = "t3.medium", count = 1 }
      }
      security_rules = [
        {
          port        = 80
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTP"
          enabled     = true
        },
        {
          port        = 443
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTPS"
          enabled     = true
        },
        {
          port        = 22
          protocol    = "tcp"
          cidr_blocks = ["10.0.0.0/8"]
          description = "SSH"
          enabled     = true
        }
      ]
      features = {
        enable_nat_gateway     = false
        enable_vpn_gateway     = false
        enable_bastion_host    = true
        enable_monitoring      = false
        enable_backup          = false
      }
      tags = {
        Environment = "development"
        CostCenter  = "engineering"
      }
    }
    staging = {
      vpc_cidr = "10.1.0.0/16"
      subnets = {
        public  = ["10.1.1.0/24", "10.1.2.0/24"]
        private = ["10.1.10.0/24", "10.1.20.0/24"]
      }
      instances = {
        web = { type = "t3.small", count = 2 }
        app = { type = "t3.medium", count = 2 }
        db  = { type = "r5.large", count = 1 }
      }
      security_rules = [
        {
          port        = 80
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTP"
          enabled     = true
        },
        {
          port        = 443
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTPS"
          enabled     = true
        },
        {
          port        = 22
          protocol    = "tcp"
          cidr_blocks = ["192.168.1.0/24"]
          description = "SSH from office"
          enabled     = true
        }
      ]
      features = {
        enable_nat_gateway     = true
        enable_vpn_gateway     = false
        enable_bastion_host    = true
        enable_monitoring      = true
        enable_backup          = true
      }
      tags = {
        Environment = "staging"
        CostCenter  = "engineering"
      }
    }
    prod = {
      vpc_cidr = "10.2.0.0/16"
      subnets = {
        public  = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]
        private = ["10.2.10.0/24", "10.2.20.0/24", "10.2.30.0/24"]
      }
      instances = {
        web = { type = "c5.large", count = 3 }
        app = { type = "c5.xlarge", count = 3 }
        db  = { type = "r5.2xlarge", count = 2 }
      }
      security_rules = [
        {
          port        = 80
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTP"
          enabled     = true
        },
        {
          port        = 443
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTPS"
          enabled     = true
        },
        {
          port        = 22
          protocol    = "tcp"
          cidr_blocks = ["192.168.1.0/24"]
          description = "SSH from office only"
          enabled     = true
        }
      ]
      features = {
        enable_nat_gateway     = true
        enable_vpn_gateway     = true
        enable_bastion_host    = false
        enable_monitoring      = true
        enable_backup          = true
      }
      tags = {
        Environment = "production"
        CostCenter  = "engineering"
        Compliance  = "required"
      }
    }
  }
  
  validation {
    condition = alltrue([
      for env_name, env in var.environments : can(cidrnetmask(env.vpc_cidr))
    ])
    error_message = "All VPC CIDR blocks must be valid."
  }
  
  validation {
    condition = alltrue([
      for env_name, env in var.environments : alltrue([
        for cidr in concat(env.subnets.public, env.subnets.private) : can(cidrnetmask(cidr))
      ])
    ])
    error_message = "All subnet CIDR blocks must be valid."
  }
  
  validation {
    condition = alltrue([
      for env_name, env in var.environments : alltrue([
        for instance_name, instance in env.instances : contains([
          "t3.micro", "t3.small", "t3.medium", "t3.large",
          "c5.large", "c5.xlarge", "c5.2xlarge",
          "r5.large", "r5.xlarge", "r5.2xlarge"
        ], instance.type)
      ])
    ])
    error_message = "Instance types must be from approved list."
  }
}

variable "enable_csv_resources" {
  description = "Enable creation of resources from CSV files"
  type        = bool
  default     = true
}

variable "admin_email" {
  description = "Administrator email for notifications"
  type        = string
  sensitive   = true
  default     = "admin@example.com"
  
  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.admin_email))
    error_message = "Admin email must be a valid email address."
  }
}

variable "app_secrets" {
  description = "Application secrets"
  type = object({
    database_password = string
    api_key          = string
    jwt_secret       = string
  })
  sensitive = true
  default = {
    database_password = "changeme123!"
    api_key          = "api_key_placeholder"
    jwt_secret       = "jwt_secret_placeholder"
  }
}