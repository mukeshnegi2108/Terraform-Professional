# Terraform Professional: Section 2 - Practice Exercises

---

## Easy

### 1. Version Constraint Exercise
**Task:**  
Set up a Terraform configuration that only allows Terraform version 1.9.1 or newer.

**Solution:**
```hcl
terraform {
  required_version = ">= 1.9.1"
}
```

---

### 2. Provider Version Lock Exercise
**Task:**  
Configure the AWS provider to use exactly version 5.54.1.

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

---

### 3. Local Backend Initialization
**Task:**  
Initialize a Terraform project with the default local backend and create a simple resource (e.g., a random pet name).

**Solution:**
```hcl
resource "random_pet" "example" {
  length = 2
}
```
Run:
```sh
terraform init
terraform apply
```
Check for `terraform.tfstate` in your directory.

---

## Medium

### 4. S3 Remote Backend Configuration
**Task:**  
Configure your Terraform project to use an S3 bucket as the backend for state storage.

**Solution:**
```hcl
terraform {
  backend "s3" {
    bucket = "my-terraform-state-bucket"
    key    = "state/section2/terraform.tfstate"
    region = "us-east-1"
  }
}
```
Run:
```sh
terraform init
```
Follow prompts to migrate state.

---

### 5. State Locking Demonstration
**Task:**  
Simulate state locking by running `terraform apply` in two terminals at the same time. Observe the lock error.

**Solution:**
1. Open two terminals in the same project directory.
2. In both, run:
   ```sh
   terraform apply
   ```
3. One will proceed, the other will show an error like:
   ```
   Error acquiring the state lock
   ```

---

### 6. State Command Practice
**Task:**  
List all resources in your state file and remove one from state (without deleting the actual resource).

**Solution:**
```sh
terraform state list
terraform state rm random_pet.example
```

---

### 7. Force Unlock Exercise
**Task:**  
Manually unlock a stuck state lock.

**Solution:**
1. Find the lock ID (from error message or `.terraform` directory).
2. Run:
   ```sh
   terraform force-unlock <LOCK_ID>
   ```

---

## Hard

### 8. Remote State Data Source
**Task:**  
Fetch an output value from another Terraform state file stored in S3.

**Solution:**
```hcl
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "my-terraform-state-bucket"
    key    = "network/terraform.tfstate"
    region = "us-east-1"
  }
}

output "network_public_ip" {
  value = data.terraform_remote_state.network.outputs.public_ip
}
```

---

### 9. Terraform Testing Framework - Assertion
**Task:**  
Write a test that asserts an S3 bucket name variable is at least 3 characters and all lowercase.

**Solution:**
```hcl
variable "s3_bucket_name" {
  type = string
}

assert {
  condition     = length(var.s3_bucket_name) >= 3 && lower(var.s3_bucket_name) == var.s3_bucket_name
  error_message = "S3 bucket name must be at least 3 characters and all lowercase."
}
```

---

### 10. Automated Test File Structure
**Task:**  
Create a `.tf test.cl` file that tests a module with two different variable values and asserts the output is not empty.

**Solution:**
```hcl
# File: bucket_name.tf test.cl
run "default" {
  variables {
    s3_bucket_name = "mybucket"
  }
  assert {
    condition     = length(module.my_bucket.bucket_name) > 0
    error_message = "Bucket name output is empty"
  }
}

run "invalid" {
  variables {
    s3_bucket_name = "A"
  }
  assert {
    condition     = length(module.my_bucket.bucket_name) > 0
    error_message = "Bucket name output is empty"
  }
}
```

---

### 11. State Replace Provider
**Task:**  
Switch all resources in your state from the `hashicorp/aws` provider to a new provider source.

**Solution:**
```sh
terraform state replace-provider 'hashicorp/aws' 'mycorp/aws'
```

---

### 12. Best Practices Recap
**Task:**  
List three best practices for state management and explain why each is important.

**Solution:**
- **Never edit `terraform.tfstate` manually:** Prevents state corruption.
- **Use remote backends for teams:** Enables collaboration and state locking.
- **Use `terraform state` commands for changes:** Ensures safe, trackable state