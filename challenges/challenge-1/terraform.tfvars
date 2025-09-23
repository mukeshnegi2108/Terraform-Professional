aws_region    = "us-east-1"
project_name  = "web-app"
environment   = "dev"
instance_type = "t3.micro"
user_count    = 2

bucket_names = [
  "logs",
  "assets",
  "backups"
]