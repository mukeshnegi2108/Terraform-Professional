# Domain 1:  Manage resource lifecycle

This Section covers essential Terraform CLI commands, options, automation best practices, plugin management, static analysis, resource targeting, import, and state management. Use it as a reference for both manual and automated workflows.

---
## Table of Contents

1. [Terraform CLI Commands & Options](#1-terraform-cli-commands--options)
2. [Automation Best Practices](#2-automation-best-practices)
3. [Plugin Management & Air-Gapped Environments](#3-plugin-management--air-gapped-environments)
4. [Static Analysis & Security](#4-static-analysis--security)
5. [Terraform Plan Files](#5-terraform-plan-files)
6. [Importing Existing Resources](#6-importing-existing-resources)
7. [Resource Targeting & Dependencies](#7-resource-targeting--dependencies)
8. [Random Integer Resource](#8-random-integer-resource)
9. [State Management: Moved Blocks](#9-state-management-moved-blocks)
10. [Summary Table](#summary-table)

---

## 1. Terraform CLI Commands & Options

### Core Commands

- `terraform init`
- `terraform plan`
- `terraform apply`
- `terraform destroy`
- `terraform fmt`
- `terraform validate`

Each command supports multiple **options/flags** for granular control.

### Common Options & Their Importance

| Option            | Purpose                                                                                  | Example Usage                                   |
|-------------------|------------------------------------------------------------------------------------------|-------------------------------------------------|
| `-input=false`    | Prevents interactive prompts (fail fast in automation)                                   | `terraform plan -input=false`                   |
| `-no-color`       | Disables colored output (machine-friendly logs)                                          | `terraform plan -no-color > plan.txt`           |
| `-detailed-exitcode` | Returns specific exit codes for automation                                            | `terraform plan -detailed-exitcode`             |
| `-target`         | Applies/plans/destroys only specific resources                                           | `terraform apply -target=aws_s3_bucket.example` |
| `-refresh=false`  | Skips state refresh (faster, but use with caution)                                       | `terraform plan -refresh=false`                 |
| `-var`            | Sets variable values inline                                                              | `terraform plan -var 'env=prod'`                |
| `-out=<file>`     | Saves plan to a file for later application                                               | `terraform plan -out=infra.plan`                |

#### Example

```bash
terraform plan -no-color -detailed-exitcode -var 'env=prod' -refresh=false -input=false
terraform init -backend-config="bucket=my-tf-state" -input=false
```

---

## 2. Automation Best Practices

### Preventing Interactive Prompts

- **Problem:** Terraform prompts for missing variables, causing CI/CD jobs to hang.
- **Solution:** Always use `-input=false` in automation. Fails fast if required inputs are missing.

### Clean Output for Automation

- **Problem:** Colored output and extra suggestions clutter logs.
- **Solution:** Use `-no-color` and set the environment variable `TF_IN_AUTOMATION=true`.

#### Setting `TF_IN_AUTOMATION`

- **Unix/macOS:**
  ```bash
  export TF_IN_AUTOMATION=true
  ```
- **Windows:**
  ```powershell
  set TF_IN_AUTOMATION=true
  ```

**Benefits:**  
- Concise, machine-friendly logs  
- Easier troubleshooting  
- Reduced storage requirements

---

## 3. Plugin Management & Air-Gapped Environments

### Plugin Caching

- **Problem:** `terraform init` downloads large provider plugins for every project.
- **Solution:** Use a local plugin cache to speed up initialization and reduce bandwidth.

**Benefits:**  
- Faster `init`  
- Lower bandwidth usage  
- More reliable in restricted environments

### File System Mirror

- **Problem:** Air-gapped or restricted environments can't access the public registry.
- **Solution:** Download provider plugins on a connected system, transfer to a local mirror, and configure Terraform to use it.

**Benefits:**  
- Works without internet  
- Supports NFS/private repositories  
- Reliable provider installation

---

## 4. Static Analysis & Security

### Why Use Static Analysis?

- Detects security issues, best practice violations, and quality problems before deployment.
- Reduces risk and enforces standards.

### General Tools

- **SonarQube:** Multi-language, checks for bugs and vulnerabilities.
- **ReSharper:** Code quality suggestions (mainly for .NET).

### Terraform-Specific: Checkov

- Scans Terraform code and plans for:
  - Security issues (e.g., open security groups, hardcoded secrets)
  - Best practice violations
  - Quality/reliability concerns

#### Workflow Example

1. **Code-level scan:**  
   ```bash
   checkov -d .
   ```
2. **Plan-level scan:**  
   ```bash
   terraform plan -out=plan.binary
   terraform show -json plan.binary > plan.json
   checkov -f plan.json
   ```

**Benefits:**  
- Early feedback  
- Over 750 ready-made policies  
- Custom rules supported  
- Reduces risk of insecure deployments

---

## 5. Terraform Plan Files

### Saving & Applying Plans

- Save a plan:  
  ```bash
  terraform plan -out=infra.plan
  ```
- Apply the saved plan:  
  ```bash
  terraform apply infra.plan
  ```

**Benefits:**  
- Ensures consistency (applies exactly what was planned)
- Supports audit and change management
- Plan files are binary; use `terraform show <plan>` or `terraform show -json <plan>` to inspect

**Security Note:**  
- Plan JSON may contain sensitive data; avoid uploading to third-party sites.

---

## 6. Importing Existing Resources

### Purpose

- Bring manually created resources under Terraform management.

### Terraform 1.5+ Enhancement

- **Before 1.5:** Only state was updated; you had to write config manually.
- **1.5 and later:** Both configuration and state can be generated automatically.

**Workflow:**  
- Import resource → Terraform generates code and state → Manage resource via Terraform going forward

---

## 7. Resource Targeting & Dependencies

### Default Behavior

- `plan`/`apply` affects all resources in the configuration.

### Targeting Specific Resources

- Use `-target` to operate on a specific resource:
  ```bash
  terraform apply -target=local_file.foo
  ```

**Use Cases:**  
- Update or create only one resource  
- Fix state drift for a specific resource  
- Critical updates without affecting others

**Cautions:**  
- Use sparingly; overuse can cause inconsistencies

### Targeting with Dependencies

- Targeting a resource updates it and its dependencies.
- Targeting a dependency does **not** update dependents unless required.

---

## 8. Random Integer Resource

### Purpose

- Generates a random integer for unique identifiers (e.g., S3 bucket names).

**Example:**
```hcl
resource "random_integer" "example" {
  min = 100
  max = 1000
}

output "random_value" {
  value = random_integer.example.id
}
```

---

## 9. State Management: Moved Blocks

### Problem

- Renaming/moving a resource causes Terraform to destroy and recreate it by default.

### Solution: Moved Blocks

- Prevents resource recreation by mapping old addresses to new ones.

**Syntax:**
```hcl
moved {
  from = aws_security_group.database_firewall
  to   = aws_security_group.payment_database_firewall
}
```

**Alternative:**  
- Use `terraform state mv` (CLI only, not version-controlled)

**Benefits:**  
- No downtime or resource loss  
- Visible in code and version control  
- Team collaboration and automation-friendly

---

# Summary Table

| Topic                        | Key Command/Concept                | Best Practice/Note                                  |
|------------------------------|------------------------------------|-----------------------------------------------------|
| CLI Options                  | `-input=false`, `-no-color`, etc.  | Always use in automation                            |
| Automation                   | `TF_IN_AUTOMATION`                 | Set in CI/CD                                        |
| Plugin Caching/Mirror        | Local cache, filesystem mirror     | Required for air-gapped environments                |
| Static Analysis              | Checkov, SonarQube                 | Use both code-level and plan-level scans            |
| Plan Files                   | `terraform plan -out`, `apply`     | Ensures consistency, supports audit                 |
| Import                       | `terraform import`                 | Use 1.5+ for auto code generation                   |
| Resource Targeting           | `-target`                          | Use sparingly, understand dependencies              |
| Random Integer               | `random_integer`                   | For unique resource names                           |
| State Management             | `moved` blocks, `state mv`         | Prevents resource recreation on rename/move         |

---
