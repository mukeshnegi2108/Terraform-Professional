# Terraform Professional: Section 4

This section covers advanced AWS provider usage in Terraform, including credential management, multi-account and multi-region setups, tagging strategies, role assumption, provider version locking, and debugging techniques. Use this as a reference for production-grade Terraform workflows with AWS.

---

## Table of Contents

1. [AWS CLI Credentials & Configuration](#1-aws-cli-credentials--configuration)
2. [Using Non-Default Credential Locations with Terraform](#2-using-non-default-credential-locations-with-terraform)
3. [Managing Multiple AWS Accounts: Named Profiles](#3-managing-multiple-aws-accounts-named-profiles)
4. [Using Named Profiles in Terraform](#4-using-named-profiles-in-terraform)
5. [Multiple AWS Provider Configurations (Aliases)](#5-multiple-aws-provider-configurations-aliases)
6. [Default Tags in AWS Provider](#6-default-tags-in-aws-provider)
7. [Assuming IAM Roles with Terraform](#7-assuming-iam-roles-with-terraform)
8. [Provider Version Locking (`.terraform.lock.hcl`)](#8-provider-version-locking-terraformlockhcl)
9. [Debugging Terraform](#9-debugging-terraform)
10. [Summary](#summary)

---

## 1. AWS CLI Credentials & Configuration

### 1.1. Credential & Config Files

- **credentials**: Stores AWS access key ID and secret access key.
- **config**: Stores default region and output format.

**Locations:**
- **Linux/Mac:** `~/.aws/credentials` & `~/.aws/config`
- **Windows:** `%USERPROFILE%\.aws\credentials` & `%USERPROFILE%\.aws\config`

**Managing:**
- Use `aws configure` to set up or update credentials and config.
- Manual edits are possible, but `aws configure` is safer.

**Purpose:**  
These files enable persistent authentication for AWS CLI and tools like Terraform.

**More Info:**  
See [AWS CLI config docs](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html).

---

## 2. Using Non-Default Credential Locations with Terraform

### 2.1. Default Behavior

- Terraform uses credentials/config from the default locations unless told otherwise.

### 2.2. Custom Paths

**Problem:**  
If credentials/config are stored outside the default `.aws` folder, Terraform will error:  
`no valid credential sources found.`

**Solutions:**

- **Provider Arguments:**
    ```hcl
    provider "aws" {
      shared_config_files      = ["/custom/path/config"]
      shared_credentials_files = ["/custom/path/credentials"]
      region                   = "us-east-1"
    }
    ```
- **Environment Variables (Recommended):**
    ```sh
    export AWS_CONFIG_FILE=/custom/path/config
    export AWS_SHARED_CREDENTIALS_FILE=/custom/path/credentials
    ```
    - Allows each user to set their own paths without changing Terraform code.

**Key Takeaway:**  
Use environment variables for flexibility in team environments.

---

## 3. Managing Multiple AWS Accounts: Named Profiles

### 3.1. What Are Named Profiles?

- AWS CLI supports multiple profiles for different accounts.
- Default profile is used if none specified.

### 3.2. Creating & Using Profiles

- **Create:**  
    ```sh
    aws configure --profile production
    ```
- **List:**  
    ```sh
    aws configure list-profiles
    ```
- **Use:**  
    ```sh
    aws s3 ls --profile production
    ```

**File Structure:**
- `~/.aws/config` → region/output per profile
- `~/.aws/credentials` → keys per profile

**Best Practice:**  
Always use `--profile` for non-default accounts to avoid confusion.

---

## 4. Using Named Profiles in Terraform

### 4.1. Default Behavior

- Terraform uses the `default` profile unless another is specified.

### 4.2. Specifying a Profile

- **In Provider Block:**
    ```hcl
    provider "aws" {
      profile = "account_02"
      region  = "ap-south-1"
    }
    ```
- **Via Environment Variable:**
    - **Mac/Linux:** `export AWS_PROFILE=account_02`
    - **Windows:** `set AWS_PROFILE=account_02`

**Outcome:**  
Terraform uses the credentials for the specified profile.

---

## 5. Multiple AWS Provider Configurations (Aliases)

### 5.1. Why Use Multiple Providers?

- Deploy resources to multiple regions/accounts from a single Terraform configuration.

### 5.2. How to Configure

```hcl
provider "aws" {
  region = "ap-southeast-1"
}

provider "aws" {
  region = "ap-south-1"
  alias  = "Mumbai"
}

provider "aws" {
  region = "us-east-1"
  alias  = "USA"
}
```

**Resource Association:**
```hcl
resource "aws_security_group" "prod" {
  provider = aws.USA
  # ...
}
resource "aws_security_group" "staging" {
  provider = aws.Mumbai
  # ...
}
```

**Tip:**  
If `provider` is not specified, the default provider is used.

---

## 6. Default Tags in AWS Provider

### 6.1. Why Default Tags?

- Enforces consistent tagging for auditing, cost allocation, and automation.

### 6.2. How to Use

```hcl
provider "aws" {
  region = "ap-southeast-1"
  default_tags {
    tags = {
      Team    = "Security"
      Managed = "Terraform"
      Env     = "Production"
    }
  }
}
```

**Override Example:**
```hcl
resource "aws_security_group" "example" {
  name = "demo-firewall"
  tags = {
    Team = "Networking"  # Overrides provider default
  }
}
```

**Note:**  
Default tags only apply to resources that support tagging.

---

## 7. Assuming IAM Roles with Terraform

### 7.1. Why Assume Roles?

- Users often have limited permissions; roles grant elevated, temporary access for resource creation.

### 7.2. How to Configure

```hcl
provider "aws" {
  region = "ap-southeast-1"
  assume_role {
    role_arn     = "arn:aws:iam::123456789012:role/AdminRole"
    session_name = "TerraformSession"
  }
}
```

**Workflow:**
1. Terraform uses user credentials to assume the role.
2. AWS STS returns temporary credentials.
3. Terraform uses these to manage resources.

**Benefit:**  
Secure, role-based resource creation without hardcoding privileged credentials.

---

## 8. Provider Version Locking (`.terraform.lock.hcl`)

### 8.1. Purpose

- Ensures consistent provider plugin versions across teams and environments.

### 8.2. How It Works

- `terraform init` creates/updates `.terraform.lock.hcl` with exact provider versions and hashes.
- Future `terraform init` uses the locked version, preventing accidental upgrades.

**Version Constraints:**  
Specify in `required_providers` block.  
To upgrade: `terraform init -upgrade`

**Note:**  
Lock file only tracks provider versions, not remote modules.

---

## 9. Debugging Terraform

### 9.1. Log Levels

- Set via `TF_LOG` environment variable:
    - `ERROR` < `WARN` < `INFO` < `DEBUG` < `TRACE` (most detailed)
    - Example: `export TF_LOG=TRACE`

### 9.2. Log Output

- Use `TF_LOG_PATH` to write logs to a file:
    ```sh
    export TF_LOG_PATH=terraform.log
    ```

**Benefit:**  
Detailed logs help diagnose issues with Terraform core or providers.

---

## Summary

- **Credential/config management** is foundational for AWS CLI and Terraform.
- **Named profiles** and **provider aliases** enable multi-account and multi-region deployments.
- **Default tags** and **role assumption** improve security and resource management.
- **Provider version locking** and **debugging** ensure stability



