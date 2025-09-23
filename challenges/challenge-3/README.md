## Challenge 3: Backend & State Management

This challenge focuses on **Domain 3** concepts and tests your expertise in Terraform backends, state management, remote state sharing, and testing frameworks.

### Scenario
You're architecting a multi-team Terraform infrastructure where different teams need to share state information, use remote backends for collaboration, and implement comprehensive testing. The challenge involves setting up remote backends, state sharing between projects, and implementing Terraform's testing framework.

### Learning Objectives
By completing this challenge, you will demonstrate:
- Configuring and migrating to remote backends (S3, Terraform Cloud)
- Sharing state data between Terraform configurations
- Implementing state locking and versioning
- Using terraform_remote_state data sources
- Writing and executing Terraform tests
- Managing backend configurations across environments
- Handling state backup and recovery

### Prerequisites
- AWS CLI configured with S3 and DynamoDB permissions
- Terraform CLI 1.5+ installed
- Understanding of state file structure
- Basic knowledge of testing concepts

---

## Project Structure

This challenge uses a multi-project structure simulating real-world team collaboration:

```
challenge-3/
├── foundation/          # Base infrastructure (VPC, S3, DynamoDB)
├── networking/          # Network resources using foundation state
├── applications/        # App resources using networking state
├── shared-modules/      # Reusable modules with tests
└── integration-tests/   # End-to-end test scenarios
```

---

## Tasks

### Task 1: Foundation Infrastructure with S3 Backend

**Objective:** Set up foundation infrastructure with S3 remote backend.

1. **Create S3 Backend Configuration:**
   - Configure S3 bucket for state storage
   - Set up DynamoDB table for state locking
   - Implement versioning and encryption
   - Create backend configuration for `foundation` project

2. **Deploy Foundation Resources:**
   - VPC with multiple subnets across AZs
   - Internet Gateway and NAT Gateways
   - Route tables and security groups
   - Output values for other projects to consume

3. **Backend Migration:**
   - Start with local backend
   - Migrate to S3 backend
   - Verify state is properly stored in S3

**Expected Outputs:**
```hcl
vpc_id           = "vpc-abcd1234"
public_subnets   = ["subnet-pub1", "subnet-pub2"]
private_subnets  = ["subnet-priv1", "subnet-priv2"]
security_groups  = {
  web = "sg-web123"
  app = "sg-app456"
  db  = "sg-db789"
}
```

### Task 2: Networking Project with Remote State

**Objective:** Create networking resources that consume foundation state.

1. **Remote State Data Source:**
   - Configure terraform_remote_state to read foundation outputs
   - Handle potential state unavailability gracefully
   - Implement fallback values for development

2. **Networking Resources:**
   - Load balancers using foundation VPC
   - Route53 hosted zone and records
   - ACM certificates
   - CloudFront distribution

3. **Cross-Project Dependencies:**
   - Reference foundation VPC and subnets
   - Create outputs for application layer
   - Implement proper dependency management

### Task 3: Multi-Environment Backend Configuration

**Objective:** Configure backends for multiple environments.

1. **Environment-Specific Backends:**
   - Separate S3 buckets/prefixes per environment
   - Environment-specific DynamoDB tables
   - Workspace-based or directory-based separation

2. **Backend Configuration Management:**
   - Use backend configuration files
   - Implement partial backend configuration
   - Script backend initialization for new environments

3. **State Workspace Management:**
   - Create and manage multiple workspaces
   - Implement workspace-specific variable files
   - Test workspace isolation

**Backend configurations to implement:**
```hcl
# backend-dev.hcl
bucket         = "terraform-state-dev"
key            = "foundation/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-locks-dev"
encrypt        = true

# backend-staging.hcl
bucket         = "terraform-state-staging"
key            = "foundation/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-locks-staging"
encrypt        = true
```

### Task 4: State Management Operations

**Objective:** Perform advanced state management operations.

1. **State Backup and Recovery:**
   - Create automated state backup scripts
   - Test state recovery from backup
   - Implement state versioning strategy

2. **State Surgery Operations:**
   - Move resources between state files
   - Import existing resources
   - Remove resources without destroying them
   - Rename resources using moved blocks

3. **State Debugging:**
   - Analyze state file contents
   - Debug state inconsistencies
   - Fix corrupted state scenarios

### Task 5: Terraform Cloud Backend

**Objective:** Configure and use Terraform Cloud as a backend.

1. **Terraform Cloud Setup:**
   - Create organization and workspaces
   - Configure VCS integration
   - Set up variable sets and environment variables

2. **Migration to Terraform Cloud:**
   - Migrate from S3 backend to Terraform Cloud
   - Configure remote execution
   - Set up workspace permissions

3. **Collaborative Workflows:**
   - Implement approval workflows
   - Configure notifications
   - Set up cost estimation

### Task 6: Module Testing Framework

**Objective:** Implement comprehensive module testing.

1. **Unit Tests for Modules:**
   - Create modules in `shared-modules/`
   - Write unit tests using Terraform test framework
   - Test various input combinations
   - Validate outputs and resource attributes

2. **Integration Tests:**
   - Test module integration with real AWS resources
   - Verify resource creation and configuration
   - Test resource dependencies and relationships

3. **Contract Tests:**
   - Test module interface contracts
   - Validate required inputs and outputs
   - Test error conditions and edge cases

**Example test structure:**
```hcl
# tests/vpc_module.tftest.hcl
run "valid_vpc_creation" {
  command = plan

  variables {
    vpc_cidr = "10.0.0.0/16"
    az_count = 2
  }

  assert {
    condition     = length(aws_subnet.private) == 2
    error_message = "Should create 2 private subnets"
  }
}

run "invalid_cidr_fails" {
  command = plan

  variables {
    vpc_cidr = "invalid-cidr"
    az_count = 2
  }

  expect_failures = [
    var.vpc_cidr
  ]
}
```

### Task 7: State Sharing Patterns

**Objective:** Implement different patterns for state sharing.

1. **Direct Remote State:**
   - Traditional terraform_remote_state usage
   - Handle state dependencies
   - Implement error handling

2. **State Export/Import:**
   - Export state data to external systems
   - Import data from external sources
   - Use data sources for loosely coupled sharing

3. **Service Discovery Pattern:**
   - Use AWS Systems Manager Parameter Store
   - Implement tags-based resource discovery
   - Create resource registries

### Task 8: Backend Security and Compliance

**Objective:** Implement security best practices for backends.

1. **S3 Backend Security:**
   - Bucket encryption and versioning
   - IAM policies for state access
   - S3 bucket policies and access controls

2. **State File Security:**
   - Encrypt sensitive data in state
   - Implement state access auditing
   - Secure secrets management

3. **Compliance Requirements:**
   - Implement state retention policies
   - Create audit trails
   - Document access patterns

### Task 9: Disaster Recovery

**Objective:** Implement backend disaster recovery.

1. **Backup Strategies:**
   - Automated state backups
   - Cross-region replication
   - Point-in-time recovery

2. **Recovery Testing:**
   - Test backup restoration
   - Validate state integrity
   - Test recovery procedures

3. **Business Continuity:**
   - Multi-region backend setup
   - Failover procedures
   - Recovery time objectives

### Task 10: Advanced Testing Scenarios

**Objective:** Implement comprehensive testing coverage.

1. **End-to-End Tests:**
   - Test complete infrastructure deployment
   - Validate cross-project dependencies
   - Test upgrade scenarios

2. **Performance Tests:**
   - Test large state files
   - Measure backend performance
   - Test concurrent operations

3. **Security Tests:**
   - Test access controls
   - Validate encryption
   - Test credential rotation

---

## Testing Commands

Use these commands to execute tests:

```bash
# Run all tests
terraform test

# Run specific test file
terraform test tests/vpc_module.tftest.hcl

# Run tests with verbose output
terraform test -verbose

# Run tests with specific variables
terraform test -var="environment=test"
```

## Validation Steps

After each task, verify your work:
- Check state file locations and structure
- Verify state sharing works correctly
- Confirm tests pass successfully
- Validate security configurations
- Test disaster recovery procedures

## Success Criteria

- [ ] Foundation project uses S3 backend with proper locking
- [ ] Networking project successfully consumes foundation state
- [ ] Multi-environment backends properly configured
- [ ] State management operations completed successfully
- [ ] Terraform Cloud backend configured and working
- [ ] Module tests cover various scenarios and pass
- [ ] State sharing patterns implemented correctly
- [ ] Security and compliance requirements met
- [ ] Disaster recovery procedures tested
- [ ] All integration tests pass

## Time Estimate
4-5 hours for experienced users, 6-8 hours for beginners.

---

⚠️ **Important Notes:**
- Backend changes require careful planning
- Always backup state before migrations
- Test recovery procedures in non-production environments
- Monitor state file sizes and performance