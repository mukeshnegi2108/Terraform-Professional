# Terraform Professional: Domain 1 - Practice Exercises

---

## 1. Terraform CLI Commands

### Task: Run Basic Terraform Workflow
**Description:**  
Initialize, plan, apply, and destroy a simple Terraform configuration.

**Solution:**
```sh
terraform init
terraform plan
terraform apply -auto-approve
terraform destroy -auto-approve
```

---

## 2. Automation-Friendly CLI Options

### Task: Use Automation Flags in CI/CD
**Description:**  
Run a plan with no prompts, no color, and machine-friendly output.

**Solution:**
```sh
terraform plan -input=false -no-color -detailed-exitcode -out=infra.plan
```
Set environment variable:
```sh
export TF_IN_AUTOMATION=true
```

---

## 3. Plugin Caching & Air-Gapped Environments

### Task: Use a Local Plugin Cache
**Description:**  
Configure Terraform to use a local directory for provider plugins.

**Solution:**
Create a `.terraformrc` file:
```hcl
plugin_cache_dir = "$HOME/.terraform.d/plugin-cache"
```
Run:
```sh
terraform init
```

---

## 4. Static Analysis & Security

### Task: Scan Terraform Code for Security Issues
**Description:**  
Use Checkov to scan your Terraform code and plan.

**Solution:**
```sh
checkov -d .
terraform plan -out=plan.binary
terraform show -json plan.binary > plan.json
checkov -f plan.json
```

---

## 5. Terraform Plan Files

### Task: Save and Apply a Plan File
**Description:**  
Save a plan to a file and apply it later.

**Solution:**
```sh
terraform plan -out=infra.plan
terraform apply infra.plan
```

---

## 6. Import Existing Resources

### Task: Import an AWS S3 Bucket
**Description:**  
Import an existing S3 bucket into Terraform management (Terraform 1.5+).

**Solution:**
```sh
terraform import aws_s3_bucket.example my-bucket-name
```
- Terraform 1.5+ can generate both state and configuration.

---

## 7. Resource Targeting

### Task: Apply Only a Specific Resource
**Description:**  
Apply changes only to a specific resource using `-target`.

**Solution:**
```sh
terraform apply -target=aws_s3_bucket.example
```

---

## 8. Random Integer Resource

### Task: Generate a Random Integer for Resource Naming
**Description:**  
Use the `random_integer` resource to create a unique suffix.

**Solution:**
```hcl
resource "random_integer" "example" {
  min = 100
  max = 999
}

output "random_value" {
  value = random_integer.example.id
}
```

---

## 9. State Management: Moved Blocks

### Task: Rename a Resource Without Recreation
**Description:**  
Use a `moved` block to rename a resource in your configuration.

**Solution:**
```hcl
moved {
  from = aws_security_group.old_name
  to   = aws_security_group.new_name
}
```

---

## 10. Summary Table Practice

### Task: Match Commands to Use Cases
**Description:**  
Fill in the blanks:

| Use Case                | Command/Concept                |
|-------------------------|-------------------------------|
| Automation              | `TF_IN_AUTOMATION`            |
| Plugin Caching          | `.terraformrc`                |
| Security Scan           | `checkov`                     |
| Save Plan               | `terraform plan -out`         |
| Import Resource         | `terraform import`            |
| Target Resource         | `-target`                     |
| Rename Resource         | `moved` block                 |

---

## 11. Best Practices

### Task: List Three Best Practices for Resource Lifecycle Management
**Solution:**
- Always use automation-friendly flags in CI/CD.
- Use static analysis tools before applying changes.
- Use `moved` blocks or `terraform state mv` to avoid resource recreation