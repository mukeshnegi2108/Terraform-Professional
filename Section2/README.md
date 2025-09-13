# Terraform Professional: Section 2

## Table of Contents

1. [Overview](#overview)
2. [Terraform Settings](#terraform-settings)
   - [Version Constraints](#version-constraints)
   - [Provider Constraints](#provider-constraints)
   - [Other Configurable Settings](#other-configurable-settings)
3. [Backend Configuration](#backend-configuration)
   - [Purpose](#purpose)
   - [Problems with Local Backend](#problems-with-local-backend)
   - [Remote Backend Solution](#remote-backend-solution)
   - [S3 Backend Demo](#s3-backend-demo)
   - [Important Notes](#important-notes)
4. [State Management](#state-management)
   - [State Locking](#state-locking)
   - [State Commands & Best Practices](#state-commands--best-practices)
5. [Remote State Data Source](#remote-state-data-source)
6. [Testing Framework](#testing-framework)
   - [Overview & Why](#overview--why)
   - [How It Works](#how-it-works)
   - [Testing Scope](#testing-scope)
   - [Assertions](#assertions)
   - [Test File Structure & Features](#test-file-structure--features)
7. [Summary](#summary)

---

## Overview

This section covers advanced Terraform configuration and testing practices for production-grade infrastructure:

- Validate configuration with language features
- Query providers using data sources
- Compute and interpolate data using HCL functions
- Use meta-arguments in configuration
- Configure input variables and outputs, including complex types
- Manage sensitive data securely

---

## Terraform Settings

### Version Constraints

Use the `required_version` attribute in the `terraform` block to ensure only compatible Terraform versions are used:

```hcl
terraform {
  required_version = "1.9.1"
}
```

If the version does not match, execution fails.

### Provider Constraints

Lock provider versions to prevent breaking changes:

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

Terraform downloads and locks the specified version during `terraform init`.

### Other Configurable Settings

- **Backend configuration** (state storage)
- **Experimental features**
- **Provider metadata**

All are defined inside the `terraform` block.

---

## Backend Configuration

### Purpose

Defines where Terraform stores its state file.

- **Default:** Local backend (`terraform.tfstate` on disk).  
  Suitable for small projects, but not ideal for collaboration.

### Problems with Local Backend

- Difficult for teams to collaborate.
- Storing state in Git can cause issues.

### Remote Backend Solution

- **Code:** Stored in a central Git repository.
- **State file:** Stored in a central backend (e.g., S3, Consul, Kubernetes, etc.).
- Terraform always reads/writes state from the backend.

### S3 Backend Demo

- Configure `backend.tf` with S3 backend.
- Run `terraform apply` to create resources.
- No local `terraform.tfstate` file; state is stored in S3.
- Download `.tfstate` from S3 to verify resource details.

### Important Notes

- **Access control:** Remote state requires credentials (e.g., AWS access keys for S3).
- **State locking:** Backend must support locking to avoid conflicts when multiple users work simultaneously.

---

## State Management

### State Locking

Prevents simultaneous write operations on the same state file.

- When a write operation starts, Terraform creates a lock file (`terraform.tfstate.lock.info`).
- Lock file includes: lock ID, user info, timestamp, and path.
- Other users attempting to write receive an error:  
  **“Error acquiring the state lock”**
- Lock file is deleted after the operation completes.

#### Key Points

- State locking is automatic for all write operations.
- If locking fails, Terraform stops (no unsafe writes).
- Not all backends support locking—check backend documentation.
- Local backend does support locking.

#### Force Unlock

- Use `terraform force-unlock <LOCK_ID>` to manually unlock if auto-unlock fails.
- **Warning:** Use cautiously; unlocking during an operation risks state corruption.

### State Commands & Best Practices

**Never modify `terraform.tfstate` manually** — risk of corruption.  
Use `terraform state` subcommands for safe management:

- `terraform state list` – List all resources tracked in state.
- `terraform state show <address>` – Show attributes of a specific resource.
- `terraform state pull` – Pull full state from backend to stdout.
- `terraform state rm <address>` – Remove resource from state (keeps it in cloud but unmanaged).
- `terraform state mv <old> <new>` – Move resource in state to a new address (avoids destroy/recreate).
- `terraform state replace-provider <old> <new>` – Switch provider reference in state.

**Best Practices:**

- Always use state commands, not manual edits.
- `rm` helps stop managing resources without destroying them.
- `mv` avoids accidental resource replacement.
- `replace-provider` allows safe provider migration.

---

## Remote State Data Source

### Problem

In medium/large organizations, multiple teams manage different infrastructure (e.g., Networking team creates IPs, Security team manages firewalls).  
Teams need to share outputs (like IPs) between their Terraform projects.

### Solution

- **Networking team:**  
  - Creates Elastic IP via Terraform.
  - Stores state remotely (e.g., in an S3 bucket).
  - Defines outputs (e.g., public IPs).
- **Security team:**  
  - Uses `terraform_remote_state` data source to connect to the networking team’s S3 backend.
  - Fetches IP addresses from outputs.
  - Automates whitelisting of those IPs in security groups/firewall rules.

### Benefits

- Avoids manual copy-paste of IPs.
- Automatically picks up new values when the networking team updates infrastructure.
- Enables cross-team collaboration by sharing state safely.
- Generalizes to any shared outputs.

---

## Testing Framework

### Overview & Why

- Ensures Terraform code/modules are validated before production.
- Prevents bugs from reaching users.
- Automates testing instead of relying on manual checks.
- Especially valuable for shared or frequently updated modules.

### How It Works

- Write test cases (e.g., S3 bucket naming rules: length 3–63, lowercase, no invalid prefixes).
- Run `terraform test`.
- Terraform executes the tests and reports pass/fail results.

### Testing Scope

- **Plan stage:** Validates attributes without creating resources.
- **Apply stage:** Provisions resources, verifies them, then destroys them automatically.
- Uses in-memory state, so production state isn’t affected.

### Assertions

Assertions let you write specific, condition-based test cases (e.g., variable length, naming rules):

```hcl
assert {
  condition     = length(var.s3_bucket_name) > 3
  error_message = "S3 bucket name must be greater than three characters."
}
```

- **Pass:** condition is true
- **Fail:** condition is false, error message is shown

#### Benefits

- Granular testing of variables, inputs, and resource properties.
- Flexible: can use any Terraform function in conditions.
- Provides automated, meaningful validation before deployment.

### Test File Structure & Features

- Test files use `.tf test.cl` or `.tf test.json` extensions.
- Each file can include:
  - One or more `run` blocks (each with its own assert conditions).
  - `variables` block (override/provide test-specific variable values).
  - `providers` block (override/customize provider settings for testing).

#### Features

- **Multiple Run Blocks:**  
  Multiple test scenarios in a single file; each executes independently.
- **Providers Block:**  
  Override provider settings for safe testing (e.g., different region/account).
- **Variables Block:**  
  Override main config variables for testing; test variables take highest precedence.

#### Availability

- Requires Terraform v1.6.0+.

---

## Summary

- Use the `terraform` block for version and provider constraints.
- Prefer remote backends for collaboration and safety.
- Use state commands for safe state management.
- Share outputs between teams using remote state data sources.
- Use the testing framework and assertions for automated, reliable validation before deployment.

