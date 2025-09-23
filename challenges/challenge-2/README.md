## Challenge 2: Advanced Language Features

This challenge focuses on **Domain 2** concepts and tests your mastery of advanced Terraform language features including complex data types, for expressions, validation rules, templates, and dynamic resource creation.

### Scenario
You're building a complex multi-environment infrastructure platform that needs to handle different configurations for development, staging, and production environments. The solution requires advanced data manipulation, conditional logic, and dynamic resource creation based on CSV input files.

### Learning Objectives
By completing this challenge, you will demonstrate:
- Working with complex nested data structures
- Using for expressions and conditional logic
- Implementing input validation and preconditions
- Creating dynamic resources with for_each
- Working with templatefile() and here-doc strings
- Processing CSV data for resource creation
- Using check blocks for infrastructure validation
- Handling sensitive data properly

### Prerequisites
- AWS CLI configured with appropriate permissions
- Terraform CLI 1.5+ installed
- Understanding of HCL syntax and functions
- Basic knowledge of JSON and CSV formats

---

## Tasks

### Task 1: Complex Data Structure Design

Design and implement a complex variable structure that represents multiple environments with the following requirements:

1. **Environment Configuration:** Each environment should have:
   - VPC CIDR blocks
   - Subnet configurations (public/private)
   - Instance types and counts
   - Security group rules
   - Tag specifications

2. **Validation Rules:** Add comprehensive validation for:
   - CIDR block format validation
   - Instance type allowed values
   - Port ranges for security groups
   - Environment name constraints

3. **Nested Data Access:** Create locals that extract specific values from the nested structure

**Example structure:**
```hcl
environments = {
  dev = {
    vpc_cidr = "10.0.0.0/16"
    subnets = {
      public = ["10.0.1.0/24", "10.0.2.0/24"]
      private = ["10.0.10.0/24", "10.0.20.0/24"]
    }
    instances = {
      web = { type = "t3.micro", count = 2 }
      app = { type = "t3.small", count = 1 }
    }
    security_rules = [...]
  }
}
```

### Task 2: Advanced For Expressions

Implement the following using for expressions:

1. **Flatten nested data:** Convert the nested subnet structure into a flat list
2. **Conditional filtering:** Create lists of resources based on conditions
3. **Data transformation:** Transform instance configurations into deployment plans
4. **Cross-product generation:** Create all combinations of environments and instance types

**Examples to implement:**
```hcl
# Flatten all subnets across environments
all_subnets = flatten([
  for env_name, env in var.environments : [
    for subnet_type, cidrs in env.subnets : [
      for cidr in cidrs : {
        environment = env_name
        type        = subnet_type
        cidr        = cidr
      }
    ]
  ]
])

# Generate security group rules
security_rules = {
  for rule in local.all_security_rules : 
  "${rule.environment}-${rule.port}-${rule.protocol}" => rule
  if rule.enabled
}
```

### Task 3: CSV-Based Resource Creation

Create infrastructure resources based on the provided CSV files:

1. **servers.csv:** Contains server definitions with name, environment, type, and subnet
2. **security-rules.csv:** Contains security group rules with ports, protocols, and sources
3. **users.csv:** Contains IAM user definitions with permissions and groups

**Requirements:**
- Use `csvdecode()` function to parse the files
- Create resources dynamically using for_each
- Implement error handling for invalid CSV data
- Add validation for CSV content

### Task 4: Template-Based Configuration

Create dynamic configuration files using templates:

1. **Nginx configuration:** Generate nginx.conf based on environment settings
2. **Application config:** Create app.json with environment-specific settings
3. **Init scripts:** Generate user-data scripts for EC2 instances

**Template example:**
```hcl
# nginx.conf.tpl
server {
    listen ${port};
    server_name ${server_name};
    
    %{ for location in locations ~}
    location ${location.path} {
        proxy_pass ${location.backend};
    }
    %{ endfor ~}
}
```

### Task 5: Advanced Validation and Preconditions

Implement comprehensive validation:

1. **Custom validation functions:** Create reusable validation logic
2. **Cross-field validation:** Validate relationships between variables
3. **Preconditions:** Add preconditions to data sources and resources
4. **Check blocks:** Implement infrastructure health checks

**Examples:**
```hcl
# Validate CIDR doesn't overlap
validation {
  condition = length([
    for cidr in local.all_cidrs : cidr
    if can(cidrnetmask(cidr))
  ]) == length(local.all_cidrs)
  error_message = "All CIDR blocks must be valid."
}

# Precondition example
data "aws_availability_zones" "available" {
  state = "available"
  
  lifecycle {
    precondition {
      condition     = length(self.names) >= 2
      error_message = "At least 2 AZs must be available"
    }
  }
}
```

### Task 6: Conditional Resource Creation

Implement conditional logic for resource creation:

1. **Environment-based resources:** Create different resources per environment
2. **Feature flags:** Use boolean variables to enable/disable features
3. **Conditional blocks:** Use dynamic blocks for optional configurations

**Examples:**
```hcl
# Conditional resource creation
resource "aws_instance" "bastion" {
  count = var.enable_bastion ? 1 : 0
  # ... configuration
}

# Dynamic blocks
dynamic "ingress" {
  for_each = var.enable_ssh ? [1] : []
  content {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.admin_cidrs
  }
}
```

### Task 7: Sensitive Data Handling

Implement proper sensitive data management:

1. **Sensitive variables:** Mark appropriate variables as sensitive
2. **Sensitive outputs:** Handle sensitive data in outputs
3. **Sensitive interpolation:** Use sensitive data in resources
4. **Vault integration:** Fetch secrets from HashiCorp Vault (if available)

### Task 8: Advanced String Manipulation

Implement complex string operations:

1. **Here-doc strings:** Create multi-line scripts with proper escaping
2. **String functions:** Use advanced string functions for data processing
3. **Regex patterns:** Validate and extract data using regex
4. **JSON encoding:** Create complex JSON structures

### Task 9: Error Handling and Debugging

Implement robust error handling:

1. **Try function:** Use try() for safe operations
2. **Can function:** Test expressions before execution
3. **Error messages:** Provide clear, actionable error messages
4. **Debug outputs:** Add debug information for troubleshooting

### Task 10: Integration Testing

Create comprehensive tests:

1. **Check blocks:** Validate infrastructure state
2. **Data validation:** Verify data source outputs
3. **Resource testing:** Test resource configurations
4. **End-to-end testing:** Validate complete deployment

---

## Validation Steps

After each task, verify your work:
- Validate complex data structures are correctly parsed
- Verify for expressions produce expected results
- Test CSV parsing with valid and invalid data
- Confirm templates generate correct configurations
- Validate all validation rules work as expected

## Success Criteria

- [ ] Complex nested data structures properly designed and validated
- [ ] For expressions correctly transform and filter data
- [ ] CSV-based resources created successfully from input files
- [ ] Templates generate correct configuration files
- [ ] Validation rules prevent invalid configurations
- [ ] Conditional logic works for all scenarios
- [ ] Sensitive data handled appropriately
- [ ] String manipulation produces expected results
- [ ] Error handling prevents failures gracefully
- [ ] All tests pass and infrastructure validates correctly

## Files Provided

- `servers.csv` - Server definitions for dynamic creation
- `security-rules.csv` - Security group rule specifications  
- `users.csv` - IAM user and permission definitions
- `nginx.conf.tpl` - Nginx configuration template
- `app-config.json.tpl` - Application configuration template

## Time Estimate
3-4 hours for experienced users, 5-6 hours for beginners.

---

⚠️ **Remember:** This challenge creates complex AWS resources. Monitor costs and validate configurations before applying.