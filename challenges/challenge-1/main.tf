# BROKEN CONFIGURATION - FIX THE ERRORS BELOW

# Generate random suffix for unique resource names
resource "random_pet" "suffix" {
  length = 2
}

# Data source to get the latest Amazon Linux AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# ERROR 1: Missing required argument and syntax error
resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-sg-${random_pet.suffix.id}"
  description = "Security group for web application"
  # Missing vpc_id argument
  
  # ERROR 2: Invalid syntax in ingress rule
  ingress = {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  # ERROR 3: Wrong block syntax for egress
  egress = {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name = "${var.project_name}-security-group"
  }
}

# ERROR 4: Invalid reference to security group
resource "aws_instance" "web" {
  count                  = 2
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  
  # ERROR 5: Missing subnet_id or not in public subnet
  # associate_public_ip_address = true
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Web Server ${count.index + 1}</h1>" > /var/www/html/index.html
  EOF
  
  tags = {
    Name = "${var.project_name}-instance-${count.index + 1}"
  }
}

# ERROR 6: Invalid for_each usage with wrong data type
resource "aws_s3_bucket" "app_buckets" {
  for_each = var.bucket_names
  
  # ERROR 7: Incorrect string interpolation
  bucket = "${var.project_name}-${each.value}-${random_pet.suffix.id}"
  
  # ERROR 8: This argument was removed in AWS provider v4
  acl = "private"
  
  tags = {
    Name        = "${var.project_name}-${each.value}"
    Environment = var.environment
  }
}

# ERROR 9: Using removed versioning argument
resource "aws_s3_bucket_versioning" "app_bucket_versioning" {
  for_each = aws_s3_bucket.app_buckets
  
  bucket = each.value.id
  versioning_configuration {
    status = "Enabled"
  }
}

# ERROR 10: Incorrect depends_on reference
resource "aws_s3_object" "sample_files" {
  for_each = aws_s3_bucket.app_buckets
  
  bucket  = each.value.id
  key     = "sample.txt"
  content = "This is a sample file in ${each.value.id}"
  
  # ERROR 11: Wrong resource reference in depends_on
  depends_on = [aws_s3_bucket_versioning.app_bucket_versioning]
}

# ERROR 12: Invalid count and for_each combination
resource "aws_iam_user" "app_users" {
  count = var.user_count
  for_each = toset(["user1", "user2"])
  
  name = "${var.project_name}-user-${count.index}"
  
  tags = {
    Environment = var.environment
  }
}

# ERROR 13: Invalid resource reference
resource "aws_iam_user_policy" "app_user_policy" {
  count = var.user_count
  
  name = "${var.project_name}-policy-${count.index}"
  user = aws_iam_user.app_users[count.index].name
  
  # ERROR 14: Invalid JSON syntax
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = [
          # ERROR 15: Invalid reference to for_each resource in count context
          for bucket in aws_s3_bucket.app_buckets : "${bucket.arn}/*"
        ]
      }
    ]
  })
}

# ERROR 16: Resource with invalid argument
resource "aws_s3_bucket_public_access_block" "app_buckets_pab" {
  for_each = aws_s3_bucket.app_buckets
  
  bucket = each.value.id
  
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
  
  # ERROR 17: This is not a valid argument
  block_all_public_access = true
}