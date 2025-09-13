# Terraform Professional: Section 1 - Practice Exercises

##############################
# 1. String Handling Exercise
##############################
# Task: Create a local value using a here-doc string that contains a multi-line bash script.
# Solution:
locals {
  user_data = <<-EOF
    #!/bin/bash
    echo "Hello, Terraform!"
    echo "User: \"admin\""
    echo -e "Path: C:\\\\Users\\\\admin"
  EOF
}

##############################
# 2. Data Types Exercise
##############################
# Task: Define variables for a list of strings, a set of strings, and a map of strings.
# Solution:
variable "my_list" {
  type    = list(string)
  default = ["apple", "banana", "cherry"]
}

variable "my_set" {
  type    = set(string)
  default = ["apple", "banana", "apple"]
}

variable "my_map" {
  type    = map(string)
  default = {
    env  = "dev"
    team = "ops"
  }
}

##############################
# 3. Nested Data Exercise
##############################
# Task: Output the name of the first server from a list of objects.
# Solution:
variable "servers" {
  type = list(object({
    name = string
    tags = map(string)
  }))
  default = [
    { name = "web1", tags = { role = "frontend" } },
    { name = "web2", tags = { role = "backend" } }
  ]
}

output "first_server_name" {
  value = var.servers[0].name
}

##############################
# 4. Data Source Exercise
##############################
# Task: Use a data source to fetch the latest Ubuntu AMI from AWS.
# Solution:
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

output "ubuntu_ami_id" {
  value = data.aws_ami.ubuntu.id
}

##############################
# 5. Input Validation Exercise
##############################
# Task: Create a variable for a password with a validation rule (min 12 chars).
# Solution:
variable "db_password" {
  type = string
  validation {
    condition     = length(var.db_password) >= 12
    error_message = "Password must be at least 12 characters."
  }
}

##############################
# 6. Meta Arguments & Lifecycle
##############################
# Task: Create an S3 bucket with prevent_destroy and ignore_changes on tags.
# Solution:
resource "aws_s3_bucket" "example" {
  bucket = "my-unique-bucket-123456"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags]
  }
}

##############################
# 7. Sensitive Data Handling
##############################
# Task: Output a sensitive variable.
# Solution:
variable "secret_token" {
  type      = string
  sensitive = true
}

output "my_secret_token" {
  value     = var.secret_token
  sensitive = true
}

##############################
# 8. Advanced Collection Handling
##############################
# Task: Create IAM users from a set using for_each.
# Solution:
variable "user_names" {
  type    = set(string)
  default = ["alice", "bob", "carol"]
}

resource "aws_iam_user" "users" {
  for_each = var.user_names
  name     = each.value
}

# Task: Use a for expression to uppercase all user names.
output "upper_case_names" {
  value = [for name in var.user_names : upper(name)]
}

##############################
# 9. Templatefile Usage
##############################
# Task: Render a template file with variables.
# Solution:
# File: nginx.conf.tpl
# server {
#   listen ${port};
#   server_name ${server_name};
# }
locals {
  nginx_conf = templatefile("${path.module}/nginx.conf.tpl", {
    port        = 80
    server_name = "prod"
  })
}

##############################
# 10. Check Block Exercise
##############################
# Task: Check if a website is up (status 200).
# Solution:
check "website_checker" {
  data "http" "example" {
    url = "https://google.com"
  }
  assert {
    condition     = data.http.example.status_code == 200
    error_message = "Website is not running."
  }
}

##############################
# 11. Vault Provider Exercise
##############################
# Task: Fetch a secret from Vault.
# Solution:
provider "vault" {
  address = "https://vault.example.com"
  token   = var.vault_token
}

data "vault_kv_secret_v2" "example" {
  mount = "secret"
  name  = "myapp/config"
}

output "vault_secret_value" {
  value     = data.vault_kv_secret_v2.example.data["password"]
  sensitive = true
}

##############################
# 12. CSV Decode & Resource Creation
##############################
# Task: Create multiple EC2 instances from a CSV file.
# Solution:
# File: instances.csv
# instance_id,ami,instance_type
# web1,ami-12345678,t2.micro
# web2,ami-87654321,t2.small

locals {
  instances = csvdecode(file("${path.module}/instances.csv"))
  transformed = { for inst in local.instances : inst.instance_id => inst }
}

resource "aws_instance" "example" {
  for_each      = local.transformed
  ami           = each.value.ami
  instance_type = each.value.instance_type
  tags = { Name = each.value.instance_id }
}