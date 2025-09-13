# Terraform Professional: Section 3 - Practice Exercises

---

## 1. Module Basics

### Task: Use a Public Module
**Description:**  
Use the official AWS VPC module from the Terraform Registry to create a new VPC.

**Solution:**
```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.1.0"

  name = "practice-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
}
```

---

## 2. Module Selection

### Task: Evaluate a Module Before Use
**Description:**  
List three criteria you should check before using a public Terraform module.

**Solution:**
- Number of downloads and recent updates (popularity and maintenance).
- Active GitHub repository with multiple contributors.
- Clear documentation and usage examples.

---

## 3. Module Structure

### Task: Create a Simple Module
**Description:**  
Write a reusable module that creates an S3 bucket with a variable name.

**Solution:**
**Directory structure:**
```
modules/
  s3_bucket/
    main.tf
    variables.tf
    outputs.tf
```
**main.tf**
```hcl
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
}
```
**variables.tf**
```hcl
variable "bucket_name" {
  type = string
}
```
**outputs.tf**
```hcl
output "bucket_id" {
  value = aws_s3_bucket.this.id
}
```
**Usage:**
```hcl
module "my_bucket" {
  source      = "./modules/s3_bucket"
  bucket_name = "my-practice-bucket"
}
```

---

## 4. Module Variables

### Task: Add More Flexibility
**Description:**  
Modify your S3 bucket module to accept a map of tags as a variable.

**Solution:**
**variables.tf**
```hcl
variable "tags" {
  type    = map(string)
  default = {}
}
```
**main.tf**
```hcl
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
  tags   = var.tags
}
```
**Usage:**
```hcl
module "my_bucket" {
  source      = "./modules/s3_bucket"
  bucket_name = "my-practice-bucket"
  tags        = { env = "dev", team = "ops" }
}
```

---

## 5. Module Outputs

### Task: Use Module Outputs in Root Module
**Description:**  
Output the S3 bucket ID from your module in your root configuration.

**Solution:**
```hcl
output "practice_bucket_id" {
  value = module.my_bucket.bucket_id
}
```

---

## 6. Cross-Module Collaboration

### Task: Pass Module Output to Another Resource
**Description:**  
Create an S3 bucket using a module, then use its output to create an S3 bucket policy resource.

**Solution:**
```hcl
resource "aws_s3_bucket_policy" "example" {
  bucket = module.my_bucket.bucket_id
  policy = data.aws_iam_policy_document.example.json
}
```

---

## 7. Module Version Pinning

### Task: Pin Module Version
**Description:**  
Use a specific version of a public module and explain why version pinning is important.

**Solution:**
```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.1.0"
  # ...other variables...
}
```
**Explanation:**  
Pinning the version prevents unexpected changes or breaking updates when the module is updated upstream.

---

## 8. Module Input Validation

### Task: Add Validation to a Module Variable
**Description:**  
Add a validation rule to ensure the S3 bucket name is at least 3 characters.

**Solution:**
```hcl
variable "bucket_name" {
  type = string
  validation {
    condition     = length(var.bucket_name) >= 3
    error_message = "Bucket name must be at least 3 characters."
  }
}
```

---

## 9. Practical Workflow

### Task: End-to-End Module Usage
**Description:**  
Show the commands to initialize, plan, apply, and destroy a configuration using your module.

**Solution:**
```sh
terraform init
terraform plan
terraform apply -auto-approve
terraform destroy -auto-approve
```

---

## 10. Best Practices

### Task: List Three Best Practices for Module Use
**Solution:**
- Always review and pin module versions.
- Use variables and outputs for flexibility and collaboration.
- Prefer modules with active maintenance