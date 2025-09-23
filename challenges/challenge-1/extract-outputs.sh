#!/bin/bash

# Script to extract Terraform outputs to files
# Run this after successful terraform apply

echo "Extracting Terraform outputs to files..."

# Create outputs directory if it doesn't exist
mkdir -p outputs

# Extract bucket names
terraform output -json bucket_names | jq -r '.[]' > outputs/bucket-names.txt

# Extract user ARNs  
terraform output -json user_arns | jq -r '.[]' > outputs/user-arns.txt

# Extract instance IPs
terraform output -json instance_ips | jq -r '.[]' > outputs/instance-ips.txt

# Extract security group info
terraform output -raw security_group_id > outputs/security-info.txt
echo "" >> outputs/security-info.txt
terraform output -json security_rule_ids | jq -r '.[]' >> outputs/security-info.txt

echo "Output files created in ./outputs/ directory"