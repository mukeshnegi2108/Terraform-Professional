# Terraform Professional: Section 4 - Practice Exercises

---

## 1. AWS Credentials & Configuration

### Task: Configure AWS CLI Credentials
**Description:**  
Set up AWS CLI credentials and config for a new user.

**Solution:**
```sh
aws configure
```
- Enter your AWS Access Key ID, Secret Access Key, region, and output format.
- Verify files at `~/.aws/credentials` and `~/.aws/config`.

---

## 2. Use Non-Default Credential Locations

### Task: Use Custom Credential Paths in Terraform
**Description:**  
Configure Terraform to use AWS credentials/config files from a custom directory.

**Solution:**
```sh
export AWS_CONFIG_FILE=/custom/path/config
export AWS_SHARED_CREDENTIALS_FILE=/custom/path/credentials
```
Or in provider block:
```hcl
provider "aws" {
  shared_config_files      = ["/custom/path/config"]
  shared_credentials_files = ["/custom/path/credentials"]
  region                   = "us-east-1"
}
```

---

## 3. Named Profiles

### Task: Create and Use a Named Profile
**Description:**  
Create a profile called `production` and use it with the AWS CLI.

**Solution:**
```sh
aws configure --profile production
aws s3 ls --profile production
```

---

## 4. Use Named Profiles in Terraform

### Task: Use a Named Profile in Terraform
**Description:**  
Configure Terraform to use the `production` profile.

**Solution:**
```hcl
provider "aws" {
  profile = "production"
  region  = "us-west-2"
}
```
Or set environment variable:
```sh
export AWS_PROFILE=production
```

---

## 5. Multiple Provider Configurations (Aliases)

### Task: Deploy to Multiple Regions
**Description:**  
Configure Terraform to deploy resources in two AWS regions using provider aliases.

**Solution:**
```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  region = "us-west-2"
  alias  = "west"
}

resource "aws_s3_bucket" "east" {
  bucket = "my-east-bucket-123"
}

resource "aws_s3_bucket" "west" {
  provider = aws.west
  bucket   = "my-west-bucket-123"
}
```

---

## 6. Default Tags

### Task: Apply Default Tags to All Resources
**Description:**  
Configure the AWS provider to apply default tags to all supported resources.

**Solution:**
```hcl
provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Project = "TerraformDemo"
      Owner   = "DevOps"
      Env     = "Test"
    }
  }
}
```

---

## 7. Assume IAM Role

### Task: Assume a Role for Resource Creation
**Description:**  
Configure Terraform to assume an IAM role for all AWS operations.

**Solution:**
```hcl
provider "aws" {
  region = "us-east-1"
  assume_role {
    role_arn     = "arn:aws:iam::123456789012:role/AdminRole"
    session_name = "TerraformSession"
  }
}
```

---

## 8. Provider Version Locking

### Task: Lock AWS Provider Version
**Description:**  
Pin the AWS provider version and explain how `.terraform.lock.hcl` is used.

**Solution:**
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.54.1"
    }
  }
}
```
- Run `terraform init` to generate/update `.terraform.lock.hcl`.
- The lock file ensures all users use the same provider version.

---

## 9. Debugging Terraform

### Task: Enable Detailed Logging
**Description:**  
Enable TRACE-level logging and write logs to a file.

**Solution:**
```sh
export TF_LOG=TRACE
export TF_LOG_PATH=terraform.log
terraform plan
```
- Review `terraform.log` for troubleshooting.

---

## 10. Best Practices Recap

### Task: List Three Best Practices for AWS Provider Usage
**Solution:**
- Use named profiles and provider aliases for multi-account/region deployments.
- Always pin provider versions and commit `.terraform.lock.hcl`.
- Use default tags and IAM role assumption for security and