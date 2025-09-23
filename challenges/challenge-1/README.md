## Challenge 1: Resource Lifecycle Management

This challenge focuses on **Domain 1** concepts and tests your ability to manage Terraform resource lifecycles, fix broken configurations, handle state operations, and work with imports and targeting.

### Scenario
You've inherited a Terraform project that manages AWS infrastructure for a web application. The configuration has several issues that need to be fixed, and you need to perform various state management operations to get it working correctly.

### Learning Objectives
By completing this challenge, you will demonstrate:
- Fixing syntax and configuration errors
- Managing Terraform state operations
- Importing existing resources
- Using resource targeting
- Working with moved blocks
- Understanding dependencies and lifecycle rules

### Prerequisites
- AWS CLI configured with appropriate permissions
- Terraform CLI 1.5+ installed
- Ability to create EC2, S3, and IAM resources in AWS

---

## Tasks

### Task 1: Fix the Broken Configuration

The provided Terraform configuration has multiple syntax and logic errors. Your goal is to identify and fix these issues so the configuration can be successfully applied.

**Issues to find and fix:**
1. Syntax errors in resource blocks
2. Invalid resource references
3. Missing required arguments
4. Incorrect interpolation syntax
5. Provider configuration issues

**Expected outcome:** `terraform validate` should pass successfully.

### Task 2: Output Resource Information

Add output blocks to display the following information:
- List of S3 bucket names created
- IAM user ARNs
- EC2 instance public IP addresses
- Security group ID and rule IDs

**Format example:**
```hcl
bucket_names = [
  "web-app-logs-abc123",
  "web-app-assets-abc123"
]
user_arns = [
  "arn:aws:iam::123456789012:user/web-app-user-0",
  "arn:aws:iam::123456789012:user/web-app-user-1"
]
```

### Task 3: Save Outputs to Files

Create a shell script that saves each output value to separate files:
- `bucket-names.txt` - S3 bucket names
- `user-arns.txt` - IAM user ARNs  
- `instance-ips.txt` - EC2 instance public IPs
- `security-info.txt` - Security group and rule information

### Task 4: State Surgery Operations

Perform the following state operations:

1. **Remove without destroying:** Remove the `aws_s3_object` resources from both the configuration and state file, ensuring the actual objects remain in S3
2. **Import existing resource:** Create an additional S3 bucket manually via AWS CLI/Console, then import it into your Terraform state
3. **Move resource in state:** Use `terraform state mv` to rename one of your IAM users in the state

### Task 5: Resource Targeting

1. Use `terraform plan -target` to plan changes for only the S3 buckets
2. Use `terraform apply -target` to apply changes to only the EC2 security group
3. Document the dependencies that Terraform automatically includes

### Task 6: Lifecycle Management

Modify your configuration to:
1. Add `prevent_destroy = true` to the S3 buckets
2. Add `ignore_changes = [tags]` to the EC2 instances
3. Use `create_before_destroy = true` for the security group
4. Test these lifecycle rules by attempting to modify/destroy resources

### Task 7: Advanced State Operations

1. **State backup:** Create a backup of your state file
2. **State pull/push:** Use `terraform state pull` to examine state content, make a small modification, and push it back
3. **Moved blocks:** Add a `moved` block to handle renaming a resource without destroying it

### Task 8: Resource Dependencies

1. Create explicit dependencies using `depends_on`
2. Visualize the dependency graph using `terraform graph`
3. Analyze and document the implicit dependencies in your configuration

### Task 9: Import Workflow Testing

1. Manually create an AWS resource (e.g., an additional IAM role) outside of Terraform
2. Write the corresponding Terraform configuration
3. Import the resource using `terraform import`
4. Verify that `terraform plan` shows no changes

### Task 10: Cleanup and Validation

1. Use static analysis tools (if available) to check your configuration
2. Generate and save a plan file, then apply it
3. Destroy all resources using `terraform destroy`
4. Verify no resources remain in AWS

---

## Validation Steps

After each task, verify your work:
- Run `terraform validate` to check syntax
- Run `terraform plan` to verify intended changes
- Check AWS Console to confirm resource states
- Verify state file contents match expectations

## Success Criteria

- [ ] All configuration errors fixed and validate passes
- [ ] All outputs display correct information
- [ ] Output files created with correct content
- [ ] State operations completed without destroying resources
- [ ] Resource targeting works as expected
- [ ] Lifecycle rules prevent unwanted changes
- [ ] Import operations complete successfully
- [ ] Dependencies are properly understood and documented
- [ ] All resources cleanly destroyed at the end

## Time Estimate
2-3 hours for experienced users, 4-5 hours for beginners.

---

⚠️ **Remember:** This challenge creates real AWS resources. Monitor costs and destroy resources promptly after completion.