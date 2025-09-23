# Foundation Infrastructure

This project creates the base infrastructure including VPC, subnets, and security groups.

## Setup

1. First run with local backend:
```bash
terraform init
terraform plan
terraform apply
```

2. Then migrate to S3 backend:
```bash
# Update backend configuration
terraform init -migrate-state
```

## Resources Created

- VPC with public and private subnets
- Internet Gateway and NAT Gateways  
- Route tables
- Security groups
- Outputs for other projects