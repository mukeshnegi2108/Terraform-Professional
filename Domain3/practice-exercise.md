# Terraform Professional: Domain 3 - Practice Exercises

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
- **Use `terraform state` commands for changes:** Ensures safe, trackable state modification.

---

### 13. Advanced Provider Configuration
**Task:**  
Configure Terraform to use different AWS providers for different regions with custom retry configurations and default tags.

**Solution:**
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
  alias  = "primary"
  
  retry_mode     = "adaptive"
  max_retries    = 10
  
  default_tags {
    tags = {
      Environment = "production"
      ManagedBy   = "terraform"
      Region      = "us-east-1"
    }
  }
}

provider "aws" {
  region = "us-west-2"
  alias  = "secondary"
  
  retry_mode     = "standard"
  max_retries    = 5
  
  default_tags {
    tags = {
      Environment = "production"
      ManagedBy   = "terraform"
      Region      = "us-west-2"
    }
  }
}

resource "aws_s3_bucket" "primary" {
  provider = aws.primary
  bucket   = "my-primary-bucket-${random_id.bucket_suffix.hex}"
}

resource "aws_s3_bucket" "secondary" {
  provider = aws.secondary
  bucket   = "my-secondary-bucket-${random_id.bucket_suffix.hex}"
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}
```

---

### 14. Workspace-Specific Configuration
**Task:**  
Create a configuration that behaves differently based on the Terraform workspace, using conditional expressions.

**Solution:**
```hcl
locals {
  environment = terraform.workspace
  
  instance_config = {
    dev = {
      instance_type = "t2.micro"
      min_size      = 1
      max_size      = 2
      key_name      = "dev-key"
    }
    staging = {
      instance_type = "t3.small"
      min_size      = 2
      max_size      = 4
      key_name      = "staging-key"
    }
    prod = {
      instance_type = "t3.medium"
      min_size      = 3
      max_size      = 10
      key_name      = "prod-key"
    }
  }
  
  current_config = local.instance_config[local.environment]
}

resource "aws_instance" "web" {
  count         = local.current_config.min_size
  ami           = data.aws_ami.ubuntu.id
  instance_type = local.current_config.instance_type
  key_name      = local.current_config.key_name
  
  tags = {
    Name        = "${local.environment}-web-${count.index + 1}"
    Environment = local.environment
  }
}

# Create workspace if it doesn't exist
# terraform workspace new dev
# terraform workspace new staging
# terraform workspace new prod
```

---

### 15. Complex State Migration
**Task:**  
Demonstrate how to migrate state from local backend to S3 backend while preserving existing resources.

**Solution:**
```hcl
# Step 1: Initial configuration with local backend
terraform {
  # Local backend (default)
}

# Step 2: Add S3 backend configuration
terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "environments/prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
    
    # Optional: Additional security
    kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  }
}

# Step 3: Migration commands
# terraform init -migrate-state
# Answer "yes" when prompted to copy existing state

# Step 4: Verify migration
# terraform state list
# terraform plan (should show no changes)
```

**Prerequisites setup:**
```hcl
# Create the S3 bucket and DynamoDB table first
resource "aws_s3_bucket" "terraform_state" {
  bucket = "my-terraform-state-bucket"
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_dynamodb_table" "terraform_state_lock" {
  name           = "terraform-state-lock"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID"
  
  attribute {
    name = "LockID"
    type = "S"
  }
}
```

---

### 16. Advanced Testing with Multiple Providers
**Task:**  
Create a comprehensive test file that validates infrastructure across multiple AWS regions and includes cost optimization checks.

**Solution:**
```hcl
# File: multi_region_test.tftest.hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variables {
  primary_region   = "us-east-1"
  secondary_region = "us-west-2"
  environment      = "test"
}

provider "aws" {
  region = var.primary_region
  alias  = "primary"
}

provider "aws" {
  region = var.secondary_region
  alias  = "secondary"
}

run "validate_primary_region_resources" {
  variables {
    primary_region = "us-east-1"
  }
  
  assert {
    condition     = length(module.primary_infrastructure.bucket_id) > 0
    error_message = "Primary region bucket was not created"
  }
  
  assert {
    condition     = can(regex("us-east-1", module.primary_infrastructure.bucket_region))
    error_message = "Primary bucket is not in the correct region"
  }
}

run "validate_cross_region_replication" {
  variables {
    enable_replication = true
  }
  
  assert {
    condition = alltrue([
      module.primary_infrastructure.replication_enabled,
      length(module.secondary_infrastructure.bucket_id) > 0
    ])
    error_message = "Cross-region replication is not properly configured"
  }
}

run "cost_optimization_check" {
  assert {
    condition = alltrue([
      for instance in module.primary_infrastructure.instances :
      contains(["t3.micro", "t3.small", "t3.medium"], instance.instance_type)
    ])
    error_message = "Only cost-optimized instance types are allowed in test environment"
  }
}

run "security_compliance_check" {
  assert {
    condition = alltrue([
      module.primary_infrastructure.bucket_encryption_enabled,
      module.primary_infrastructure.bucket_public_access_blocked
    ])
    error_message = "Security requirements not met: encryption and public access blocking required"
  }
}
```

---

### 17. Dynamic Provider Configuration
**Task:**  
Create a configuration that dynamically configures providers based on input variables and local calculations.

**Solution:**
```hcl
variable "regions" {
  description = "Map of regions with their configurations"
  type = map(object({
    primary             = bool
    availability_zones  = list(string)
    instance_type      = string
    backup_retention   = number
  }))
  default = {
    "us-east-1" = {
      primary             = true
      availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c"]
      instance_type      = "t3.medium"
      backup_retention   = 30
    }
    "us-west-2" = {
      primary             = false
      availability_zones  = ["us-west-2a", "us-west-2b"]
      instance_type      = "t3.small"
      backup_retention   = 7
    }
  }
}

variable "assume_role_arn" {
  description = "IAM role to assume for each region"
  type        = map(string)
  default = {
    "us-east-1" = "arn:aws:iam::123456789012:role/TerraformRole-East"
    "us-west-2" = "arn:aws:iam::123456789012:role/TerraformRole-West"
  }
}

# Dynamic provider generation
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Primary region provider
provider "aws" {
  region = [for region, config in var.regions : region if config.primary][0]
  
  assume_role {
    role_arn     = var.assume_role_arn[[for region, config in var.regions : region if config.primary][0]]
    session_name = "TerraformPrimaryRegion"
  }
  
  default_tags {
    tags = {
      ManagedBy = "terraform"
      Primary   = "true"
    }
  }
}

# Secondary regions
provider "aws" {
  for_each = { for region, config in var.regions : region => config if !config.primary }
  
  alias  = replace(each.key, "-", "_")
  region = each.key
  
  assume_role {
    role_arn     = var.assume_role_arn[each.key]
    session_name = "TerraformSecondaryRegion-${each.key}"
  }
  
  default_tags {
    tags = {
      ManagedBy = "terraform"
      Primary   = "false"
      Region    = each.key
    }
  }
}

# Resources using dynamic providers
locals {
  primary_region = [for region, config in var.regions : region if config.primary][0]
}

resource "aws_s3_bucket" "primary" {
  bucket = "primary-bucket-${random_id.suffix.hex}"
  
  tags = {
    Type = "primary"
  }
}

resource "aws_s3_bucket" "secondary" {
  for_each = { for region, config in var.regions : region => config if !config.primary }
  
  provider = aws[replace(each.key, "-", "_")]
  bucket   = "secondary-bucket-${each.key}-${random_id.suffix.hex}"
  
  tags = {
    Type   = "secondary"
    Region = each.key
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}
```

---

### 18. Advanced State Debugging and Recovery
**Task:**  
Demonstrate advanced state debugging techniques and recovery procedures for corrupted state scenarios.

**Solution:**
```bash
# Scenario 1: Investigate state corruption
terraform state list
terraform state show aws_instance.web[0]

# Check state file integrity
terraform state pull > current_state.json
cat current_state.json | jq '.version'
cat current_state.json | jq '.resources | length'

# Scenario 2: Manual state surgery (emergency only)
# Backup current state first
terraform state pull > state_backup_$(date +%Y%m%d_%H%M%S).json

# Remove corrupted resource from state
terraform state rm aws_instance.corrupted_instance

# Re-import the resource
terraform import aws_instance.corrupted_instance i-1234567890abcdef0

# Scenario 3: State version downgrade (if needed)
# Create a script to downgrade state version
cat << 'EOF' > downgrade_state.py
#!/usr/bin/env python3
import json
import sys

def downgrade_state(input_file, output_file, target_version):
    with open(input_file, 'r') as f:
        state = json.load(f)
    
    # Modify version
    state['version'] = target_version
    state['terraform_version'] = "1.5.0"  # Compatible version
    
    # Remove incompatible fields if present
    for resource in state.get('resources', []):
        for instance in resource.get('instances', []):
            # Remove fields that didn't exist in older versions
            if 'create_before_destroy' in instance.get('attributes', {}):
                del instance['attributes']['create_before_destroy']
    
    with open(output_file, 'w') as f:
        json.dump(state, f, indent=2)

if __name__ == "__main__":
    downgrade_state('current_state.json', 'downgraded_state.json', 4)
EOF

python3 downgrade_state.py

# Push the modified state back
terraform state push downgraded_state.json
```

**Recovery Configuration:**
```hcl
# Add this to your terraform configuration for state recovery scenarios
terraform {
  required_version = ">= 1.0"
  
  # Enable detailed logging for debugging
  experiments = []
}

# Resource to help with state recovery
resource "null_resource" "state_recovery_helper" {
  triggers = {
    state_serial = timestamp()
  }
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "State Recovery Helper - Timestamp: ${timestamp()}"
      echo "Current workspace: ${terraform.workspace}"
      echo "State serial: $(terraform state pull | jq -r '.serial')"
      terraform state list > state_resources_${terraform.workspace}.txt
    EOT
  }
}

# Outputs for state debugging
output "state_debugging_info" {
  value = {
    workspace        = terraform.workspace
    state_timestamp  = timestamp()
    resource_count   = length(data.terraform_remote_state.self.outputs)
  }
}

# Self-referencing remote state for debugging
data "terraform_remote_state" "self" {
  backend = "local"
  config = {
    path = terraform.workspace == "default" ? "terraform.tfstate" : "terraform.tfstate.d/${terraform.workspace}/terraform.tfstate"
  }
}
```

---

### 19. Advanced Terraform Cloud Integration
**Task:**  
Configure a complete Terraform Cloud setup with policy enforcement, cost estimation, and automated testing pipeline.

**Solution:**
```hcl
# terraform cloud configuration
terraform {
  cloud {
    organization = "my-company"
    
    workspaces {
      tags = ["production", "aws", "web-app"]
    }
  }
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.50"
    }
  }
}

# Configure Terraform Cloud workspace programmatically
resource "tfe_workspace" "production" {
  name         = "production-web-app"
  organization = "my-company"
  
  auto_apply            = false
  file_triggers_enabled = true
  queue_all_runs       = false
  
  # VCS integration
  vcs_repo {
    identifier     = "company/web-app-infrastructure"
    branch         = "main"
    oauth_token_id = var.vcs_oauth_token_id
  }
  
  # Working directory
  working_directory = "environments/production"
  
  # Terraform version
  terraform_version = "1.6.0"
  
  # Execution mode
  execution_mode = "remote"
  
  # Enable cost estimation
  assessments_enabled = true
  
  # Global remote state sharing
  global_remote_state = false
  
  # Structured run output
  structured_run_output_enabled = true
}

# Variable set for shared configuration
resource "tfe_variable_set" "aws_credentials" {
  name          = "AWS Credentials"
  description   = "Shared AWS credentials for all workspaces"
  organization  = "my-company"
  global        = false
}

resource "tfe_variable" "aws_access_key" {
  key             = "AWS_ACCESS_KEY_ID"
  value           = var.aws_access_key_id
  category        = "env"
  sensitive       = true
  variable_set_id = tfe_variable_set.aws_credentials.id
}

resource "tfe_variable" "aws_secret_key" {
  key             = "AWS_SECRET_ACCESS_KEY"
  value           = var.aws_secret_access_key
  category        = "env"
  sensitive       = true
  variable_set_id = tfe_variable_set.aws_credentials.id
}

# Apply variable set to workspace
resource "tfe_workspace_variable_set" "aws_creds_assignment" {
  workspace_id    = tfe_workspace.production.id
  variable_set_id = tfe_variable_set.aws_credentials.id
}

# Policy set for governance
resource "tfe_policy_set" "security_compliance" {
  name          = "Security Compliance"
  description   = "Security and compliance policies for all infrastructure"
  organization  = "my-company"
  kind          = "opa"  # or "sentinel"
  global        = false
  
  # Attach to specific workspaces
  workspace_ids = [tfe_workspace.production.id]
}

# Example OPA policy
resource "tfe_policy" "require_tags" {
  name         = "require-mandatory-tags"
  description  = "Ensure all resources have mandatory tags"
  organization = "my-company"
  kind         = "opa"
  
  policy = file("${path.module}/policies/require_tags.rego")
}

resource "tfe_policy_set_parameter" "policy_attachment" {
  policy_set_id = tfe_policy_set.security_compliance.id
  policy_id     = tfe_policy.require_tags.id
}

# Notification configuration
resource "tfe_notification_configuration" "slack_notifications" {
  name             = "Slack Notifications"
  destination_type = "slack"
  enabled          = true
  workspace_id     = tfe_workspace.production.id
  
  triggers = [
    "run:planning",
    "run:needs_attention",
    "run:applying",
    "run:completed",
    "run:errored"
  ]
  
  url = var.slack_webhook_url
}
```

**Policy Example (require_tags.rego):**
```rego
package terraform.analysis

import future.keywords.contains
import future.keywords.if
import future.keywords.in

required_tags := ["Environment", "Owner", "Project"]

deny[{"msg": msg}] {
  resource := input.resource_changes[_]
  resource.type == "aws_instance"
  resource.change.actions[_] == "create"
  
  missing_tags := required_tags - object.get(resource.change.after.tags, {}, set())
  count(missing_tags) > 0
  
  msg := sprintf("AWS instance %s is missing required tags: %v", [resource.address, missing_tags])
}

deny[{"msg": msg}] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket"
  resource.change.actions[_] == "create"
  
  missing_tags := required_tags - object.get(resource.change.after.tags, {}, set())
  count(missing_tags) > 0
  
  msg := sprintf("S3 bucket %s is missing required tags: %v", [resource.address, missing_tags])
}
```

---

### 20. Performance Optimization and Large-Scale Management
**Task:**  
Implement performance optimization techniques for managing large-scale Terraform deployments with hundreds of resources.

**Solution:**
```hcl
# Performance-optimized configuration
terraform {
  required_version = ">= 1.6.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  # Experimental features for performance
  experiments = [
    # Add experimental features here as they become available
  ]
}

# Configure provider with performance optimizations
provider "aws" {
  region = var.aws_region
  
  # Optimize for performance
  max_retries                 = 10
  retry_mode                 = "adaptive"
  skip_metadata_api_check    = true
  skip_region_validation     = true
  skip_credentials_validation = false
  
  # Use assume role for better performance in multi-account scenarios
  assume_role {
    role_arn     = var.terraform_role_arn
    session_name = "TerraformSession-${random_id.session.hex}"
    external_id  = var.external_id
  }
  
  # Default tags applied efficiently to all resources
  default_tags {
    tags = local.common_tags
  }
}

# Efficient local values calculation
locals {
  # Pre-calculate commonly used values
  common_tags = {
    ManagedBy     = "terraform"
    Environment   = var.environment
    Project       = var.project_name
    CostCenter    = var.cost_center
    LastModified  = timestamp()
  }
  
  # Efficient resource mapping
  availability_zones = data.aws_availability_zones.available.names
  
  # Pre-calculate subnet configurations
  subnet_configs = {
    for i, az in local.availability_zones : az => {
      cidr_block = cidrsubnet(var.vpc_cidr, 8, i)
      az_name    = az
      tier       = i < 2 ? "public" : "private"
    }
  }
  
  # Efficient instance configurations
  instance_map = {
    for i in range(var.instance_count) : "web-${i}" => {
      subnet_id         = aws_subnet.main[local.availability_zones[i % length(local.availability_zones)]].id
      security_group_id = aws_security_group.web.id
      availability_zone = local.availability_zones[i % length(local.availability_zones)]
    }
  }
}

# Data sources for performance
data "aws_availability_zones" "available" {
  state = "available"
  
  # Cache the result
  lifecycle {
    postcondition {
      condition     = length(self.names) >= 2
      error_message = "At least 2 availability zones must be available"
    }
  }
}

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

# Efficient resource creation using for_each instead of count
resource "aws_subnet" "main" {
  for_each = local.subnet_configs
  
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.key
  map_public_ip_on_launch = each.value.tier == "public"
  
  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${each.value.tier}-${each.key}"
    Tier = each.value.tier
  })
}

# Efficient instance creation
resource "aws_instance" "web" {
  for_each = local.instance_map
  
  ami                     = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = each.value.subnet_id
  vpc_security_group_ids = [each.value.security_group_id]
  key_name               = var.key_name
  
  # Performance optimization: disable detailed monitoring for cost
  monitoring = false
  
  # Use GP3 for better performance/cost ratio
  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    iops        = 3000
    throughput  = 125
    encrypted   = true
    
    tags = merge(local.common_tags, {
      Name = "${each.key}-root-volume"
    })
  }
  
  # Efficient user data
  user_data = base64encode(templatefile("${path.module}/templates/user_data.sh", {
    instance_name = each.key
    environment   = var.environment
  }))
  
  tags = merge(local.common_tags, {
    Name = each.key
    Type = "web-server"
  })
  
  # Performance: prevent unnecessary recreation
  lifecycle {
    ignore_changes = [
      ami,  # Don't replace instances when AMI updates
      user_data  # Don't replace when user_data changes
    ]
  }
}

# Efficient outputs using for expressions
output "instance_details" {
  description = "Details of all created instances"
  value = {
    for name, instance in aws_instance.web : name => {
      id                = instance.id
      private_ip        = instance.private_ip
      availability_zone = instance.availability_zone
      subnet_id        = instance.subnet_id
    }
  }
}

# Performance monitoring outputs
output "performance_metrics" {
  description = "Metrics for performance monitoring"
  value = {
    total_instances     = length(aws_instance.web)
    total_subnets      = length(aws_subnet.main)
    availability_zones = length(data.aws_availability_zones.available.names)
    deployment_time    = timestamp()
  }
}

# Variables for performance tuning
variable "instance_count" {
  description = "Number of instances to create"
  type        = number
  default     = 3
  
  validation {
    condition     = var.instance_count > 0 && var.instance_count <= 100
    error_message = "Instance count must be between 1 and 100 for performance reasons."
  }
}

variable "parallel_operations" {
  description = "Number of parallel operations for Terraform"
  type        = number
  default     = 10
  
  validation {
    condition     = var.parallel_operations >= 1 && var.parallel_operations <= 50
    error_message = "Parallel operations must be between 1 and 50."
  }
}

# Random ID for session uniqueness
resource "random_id" "session" {
  byte_length = 4
}
```

**Performance Optimization Commands:**
```bash
# Set Terraform performance environment variables
export TF_CLI_ARGS_plan="-parallelism=10"
export TF_CLI_ARGS_apply="-parallelism=10"
export TF_LOG_PROVIDER=DEBUG  # Only for debugging

# Use partial configuration for better performance
terraform init \
  -backend-config="bucket=${TF_VAR_state_bucket}" \
  -backend-config="key=${TF_VAR_state_key}" \
  -backend-config="region=${TF_VAR_aws_region}"

# Performance-optimized plan
terraform plan \
  -parallelism=15 \
  -refresh=false \
  -target=module.networking \
  -out=optimized.tfplan

# Apply with performance settings
terraform apply \
  -parallelism=15 \
  -auto-approve \
  optimized.tfplan
```

---

### 21. Multi-Cloud State Management
**Task:**  
Create a configuration that manages infrastructure across multiple cloud providers (AWS, Azure, GCP) with centralized state management.

**Solution:**
```hcl
terraform {
  required_version = ">= 1.6.0"
  
  # Centralized state in Terraform Cloud
  cloud {
    organization = "multi-cloud-org"
    workspaces {
      name = "multi-cloud-infrastructure"
    }
  }
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}

# AWS Provider Configuration
provider "aws" {
  region = var.aws_region
  alias  = "primary"
  
  default_tags {
    tags = local.common_tags
  }
}

# Azure Provider Configuration
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    
    virtual_machine {
      delete_os_disk_on_deletion     = true
      graceful_shutdown              = false
      skip_shutdown_and_force_delete = false
    }
  }
  
  subscription_id = var.azure_subscription_id
  tenant_id       = var.azure_tenant_id
}

# Google Cloud Provider Configuration
provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
  zone    = var.gcp_zone
}

# Common configuration
locals {
  common_tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
    Project     = "multi-cloud-demo"
    Owner       = var.owner
  }
  
  # Cloud-specific naming conventions
  resource_prefix = "${var.environment}-multicloud"
}

# AWS Resources
resource "aws_vpc" "main" {
  provider = aws.primary
  
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  
  tags = merge(local.common_tags, {
    Name  = "${local.resource_prefix}-vpc"
    Cloud = "aws"
  })
}

resource "aws_subnet" "public" {
  provider = aws.primary
  
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  
  tags = merge(local.common_tags, {
    Name  = "${local.resource_prefix}-public-subnet"
    Cloud = "aws"
  })
}

resource "aws_instance" "web" {
  provider = aws.primary
  
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public.id
  
  tags = merge(local.common_tags, {
    Name  = "${local.resource_prefix}-web-server"
    Cloud = "aws"
  })
}

# Azure Resources
resource "azurerm_resource_group" "main" {
  name     = "${local.resource_prefix}-rg"
  location = var.azure_region
  
  tags = local.common_tags
}

resource "azurerm_virtual_network" "main" {
  name                = "${local.resource_prefix}-vnet"
  address_space       = ["10.1.0.0/16"]
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  
  tags = merge(local.common_tags, {
    Cloud = "azure"
  })
}

resource "azurerm_subnet" "internal" {
  name                 = "${local.resource_prefix}-internal"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.1.2.0/24"]
}

resource "azurerm_linux_virtual_machine" "web" {
  name                = "${local.resource_prefix}-vm"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"
  
  disable_password_authentication = true
  
  network_interface_ids = [
    azurerm_network_interface.main.id,
  ]
  
  admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }
  
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }
  
  tags = merge(local.common_tags, {
    Cloud = "azure"
  })
}

resource "azurerm_network_interface" "main" {
  name                = "${local.resource_prefix}-nic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  
  ip_configuration {
    name                          = "testconfiguration1"
    subnet_id                     = azurerm_subnet.internal.id
    private_ip_address_allocation = "Dynamic"
  }
  
  tags = merge(local.common_tags, {
    Cloud = "azure"
  })
}

# Google Cloud Resources
resource "google_compute_network" "vpc_network" {
  name                    = "${local.resource_prefix}-network"
  auto_create_subnetworks = false
  mtu                     = 1460
}

resource "google_compute_subnetwork" "default" {
  name          = "${local.resource_prefix}-subnet"
  ip_cidr_range = "10.2.0.0/16"
  region        = var.gcp_region
  network       = google_compute_network.vpc_network.id
}

resource "google_compute_instance" "web" {
  name         = "${local.resource_prefix}-instance"
  machine_type = "e2-micro"
  zone         = var.gcp_zone
  
  tags = ["web-server"]
  
  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      labels = {
        environment = var.environment
        managed_by  = "terraform"
        cloud       = "gcp"
      }
    }
  }
  
  network_interface {
    network    = google_compute_network.vpc_network.id
    subnetwork = google_compute_subnetwork.default.id
    
    access_config {
      # Include this section to give the VM an external IP address
    }
  }
  
  metadata = {
    ssh-keys = "debian:${file("~/.ssh/id_rsa.pub")}"
  }
  
  labels = {
    environment = var.environment
    managed_by  = "terraform"
    cloud       = "gcp"
  }
}

# Data sources
data "aws_availability_zones" "available" {
  provider = aws.primary
  state    = "available"
}

data "aws_ami" "amazon_linux" {
  provider    = aws.primary
  most_recent = true
  owners      = ["amazon"]
  
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Multi-cloud outputs
output "multi_cloud_summary" {
  description = "Summary of resources across all clouds"
  value = {
    aws = {
      vpc_id      = aws_vpc.main.id
      instance_id = aws_instance.web.id
      public_ip   = aws_instance.web.public_ip
    }
    azure = {
      resource_group = azurerm_resource_group.main.name
      vm_id         = azurerm_linux_virtual_machine.web.id
      private_ip    = azurerm_network_interface.main.private_ip_address
    }
    gcp = {
      network_id  = google_compute_network.vpc_network.id
      instance_id = google_compute_instance.web.instance_id
      external_ip = google_compute_instance.web.network_interface[0].access_config[0].nat_ip
    }
  }
}

# Cross-cloud connectivity configuration (example)
output "cross_cloud_connectivity" {
  description = "Information for setting up cross-cloud connectivity"
  value = {
    aws_vpc_cidr    = aws_vpc.main.cidr_block
    azure_vnet_cidr = azurerm_virtual_network.main.address_space[0]
    gcp_subnet_cidr = google_compute_subnetwork.default.ip_cidr_range
  }
}
```

**Variables:**
```hcl
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Resource owner"
  type        = string
}

# AWS Variables
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# Azure Variables
variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
}

variable "azure_region" {
  description = "Azure region"
  type        = string
  default     = "East US"
}

# GCP Variables
variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "gcp_zone" {
  description = "GCP zone"
  type        = string
  default     = "us-central1-a"
}
```

---

### 22. Comprehensive Security and Compliance Framework
**Task:**  
Implement a complete security and compliance framework using Terraform with policy as code, security scanning, and audit logging.

**Solution:**
```hcl
terraform {
  required_version = ">= 1.6.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Security-first provider configuration
provider "aws" {
  region = var.aws_region
  
  # Security best practices
  default_tags {
    tags = local.security_tags
  }
}

# Security-focused local values
locals {
  security_tags = {
    Environment     = var.environment
    SecurityLevel   = "high"
    DataClassification = var.data_classification
    Compliance      = join(",", var.compliance_frameworks)
    ManagedBy      = "terraform"
    Owner          = var.security_owner
    CostCenter     = var.cost_center
    BackupRequired = "true"
    Monitoring     = "enabled"
  }
  
  # Compliance requirements
  encryption_required = contains(var.compliance_frameworks, "SOC2") || contains(var.compliance_frameworks, "HIPAA")
  backup_required     = var.environment == "production"
  monitoring_required = true
}

# Security: KMS key for encryption
resource "aws_kms_key" "main" {
  description              = "Main encryption key for ${var.environment} environment"
  key_usage               = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  
  # Security: Enable key rotation
  enable_key_rotation = true
  
  # Security: Key policy
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow CloudTrail to encrypt logs"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action = [
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-main-kms-key"
    Type = "encryption"
  })
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.environment}-main-key"
  target_key_id = aws_kms_key.main.key_id
}

# Security: CloudTrail for audit logging
resource "aws_cloudtrail" "main" {
  name           = "${var.environment}-audit-trail"
  s3_bucket_name = aws_s3_bucket.audit_logs.bucket
  s3_key_prefix  = "cloudtrail-logs/"
  
  # Security: Enable log file validation
  enable_log_file_validation = true
  
  # Security: Include global service events
  include_global_service_events = true
  is_multi_region_trail        = true
  
  # Security: Enable KMS encryption
  kms_key_id = aws_kms_key.main.arn
  
  # Security: Enable insights
  insight_selector {
    insight_type = "ApiCallRateInsight"
  }
  
  # Advanced event selectors for detailed logging
  advanced_event_selector {
    name = "Log all S3 object-level API operations"
    field_selector {
      field  = "category"
      equals = ["Data"]
    }
    field_selector {
      field  = "resources.type"
      equals = ["AWS::S3::Object"]
    }
  }
  
  advanced_event_selector {
    name = "Log all management events"
    field_selector {
      field  = "category"
      equals = ["Management"]
    }
  }
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-cloudtrail"
    Type = "audit-logging"
  })
  
  depends_on = [aws_s3_bucket_policy.audit_logs]
}

# Security: S3 bucket for audit logs with strict security
resource "aws_s3_bucket" "audit_logs" {
  bucket        = "${var.environment}-audit-logs-${random_id.bucket_suffix.hex}"
  force_destroy = false  # Security: Prevent accidental deletion
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-audit-logs"
    Type = "audit-storage"
  })
}

# Security: S3 bucket versioning
resource "aws_s3_bucket_versioning" "audit_logs" {
  bucket = aws_s3_bucket.audit_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Security: S3 bucket encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "audit_logs" {
  bucket = aws_s3_bucket.audit_logs.id
  
  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.main.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

# Security: S3 bucket public access block
resource "aws_s3_bucket_public_access_block" "audit_logs" {
  bucket = aws_s3_bucket.audit_logs.id
  
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Security: S3 bucket policy for CloudTrail
resource "aws_s3_bucket_policy" "audit_logs" {
  bucket = aws_s3_bucket.audit_logs.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.audit_logs.arn
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.audit_logs.arn}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

# Security: VPC with security-first design
resource "aws_vpc" "secure" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  
  # Security: Enable VPC flow logs
  tags = merge(local.security_tags, {
    Name = "${var.environment}-secure-vpc"
    Type = "network"
  })
}

# Security: VPC Flow Logs
resource "aws_flow_log" "vpc" {
  iam_role_arn    = aws_iam_role.flow_log.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log.arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.secure.id
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-vpc-flow-logs"
    Type = "network-monitoring"
  })
}

# Security: CloudWatch log group for VPC flow logs
resource "aws_cloudwatch_log_group" "vpc_flow_log" {
  name              = "/aws/vpc/flowlogs/${var.environment}"
  retention_in_days = var.log_retention_days
  kms_key_id        = aws_kms_key.main.arn
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-vpc-flow-logs"
    Type = "logging"
  })
}

# Security: IAM role for VPC flow logs
resource "aws_iam_role" "flow_log" {
  name = "${var.environment}-vpc-flow-log-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-vpc-flow-log-role"
    Type = "iam-role"
  })
}

resource "aws_iam_role_policy" "flow_log" {
  name = "${var.environment}-vpc-flow-log-policy"
  role = aws_iam_role.flow_log.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Security: Private subnets only
resource "aws_subnet" "private" {
  count = length(var.availability_zones)
  
  vpc_id                  = aws_vpc.secure.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false  # Security: No public IPs
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-private-subnet-${count.index + 1}"
    Type = "private-subnet"
    Tier = "private"
  })
}

# Security: Security group with least privilege
resource "aws_security_group" "secure_app" {
  name_prefix = "${var.environment}-secure-app-"
  vpc_id      = aws_vpc.secure.id
  description = "Security group for secure application with least privilege access"
  
  # Security: Only allow necessary inbound traffic
  ingress {
    description = "HTTPS from ALB"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  
  ingress {
    description = "HTTP from ALB (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  
  # Security: Explicit egress rules
  egress {
    description = "HTTPS outbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    description = "HTTP outbound (for package updates)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-secure-app-sg"
    Type = "security-group"
  })
  
  lifecycle {
    create_before_destroy = true
  }
}

# Security: ALB security group
resource "aws_security_group" "alb" {
  name_prefix = "${var.environment}-alb-"
  vpc_id      = aws_vpc.secure.id
  description = "Security group for Application Load Balancer"
  
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  ingress {
    description = "HTTP (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    description = "All outbound to app servers"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    security_groups = [aws_security_group.secure_app.id]
  }
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-alb-sg"
    Type = "security-group"
  })
  
  lifecycle {
    create_before_destroy = true
  }
}

# Security: Generate secure random password
resource "random_password" "db_password" {
  length  = 32
  special = true
  
  # Store in AWS Secrets Manager
  keepers = {
    version = "1"
  }
}

# Security: Store password in Secrets Manager
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.environment}-db-password"
  description             = "Database password for ${var.environment} environment"
  kms_key_id              = aws_kms_key.main.arn
  recovery_window_in_days = var.secret_recovery_window
  
  tags = merge(local.security_tags, {
    Name = "${var.environment}-db-password"
    Type = "secret"
  })
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = random_password.db_password.result
}

# Security: TLS certificate
resource "tls_private_key" "cert" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "tls_self_signed_cert" "cert" {
  private_key_pem = tls_private_key.cert.private_key_pem
  
  subject {
    common_name  = "*.${var.domain_name}"
    organization = var.organization_name
  }
  
  validity_period_hours = 24 * 365  # 1 year
  
  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth",
  ]
}

# Data sources
data "aws_caller_identity" "current" {}

# Random suffix for unique naming
resource "random_id" "bucket_suffix" {
  byte_length = 8
}

# Security outputs
output "security_summary" {
  description = "Summary of security configurations"
  value = {
    kms_key_id                 = aws_kms_key.main.key_id
    cloudtrail_arn            = aws_cloudtrail.main.arn
    vpc_id                    = aws_vpc.secure.id
    vpc_flow_logs_enabled     = true
    encryption_enabled        = local.encryption_required
    audit_logging_enabled     = true
    secrets_manager_enabled   = true
    compliance_frameworks     = var.compliance_frameworks
  }
  sensitive = false
}

output "compliance_status" {
  description = "Compliance framework status"
  value = {
    for framework in var.compliance_frameworks : framework => {
      encryption_at_rest     = local.encryption_required
      encryption_in_transit  = true
      audit_logging         = true
      access_controls       = true
      network_segmentation  = true
      secrets_management    = true
      monitoring           = local.monitoring_required
    }
  }
}
```

**Security Variables:**
```hcl
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "data_classification" {
  description = "Data classification level"
  type        = string
  default     = "confidential"
  
  validation {
    condition     = contains(["public", "internal", "confidential", "restricted"], var.data_classification)
    error_message = "Data classification must be public, internal, confidential, or restricted."
  }
}

variable "compliance_frameworks" {
  description = "List of compliance frameworks to adhere to"
  type        = list(string)
  default     = ["SOC2", "ISO27001"]
  
  validation {
    condition = alltrue([
      for framework in var.compliance_frameworks :
      contains(["SOC2", "ISO27001", "HIPAA", "PCI-DSS", "GDPR"], framework)
    ])
    error_message = "Compliance frameworks must be from: SOC2, ISO27001, HIPAA, PCI-DSS, GDPR."
  }
}

variable "security_owner" {
  description = "Security team contact for resources"
  type        = string
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
  
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "VPC CIDR must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 90
  
  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.log_retention_days)
    error_message = "Log retention days must be a valid CloudWatch retention period."
  }
}

variable "secret_recovery_window" {
  description = "Recovery window for secrets in days"
  type        = number
  default     = 30
  
  validation {
    condition     = var.secret_recovery_window >= 7 && var.secret_recovery_window <= 30
    error_message = "Secret recovery window must be between 7 and 30 days."
  }
}

variable "domain_name" {
  description = "Domain name for certificates"
  type        = string
}

variable "organization_name" {
  description = "Organization name for certificates"
  type        = string
}
```