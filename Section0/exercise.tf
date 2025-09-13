############################################################
# PRACTICAL HANDS-ON EXERCISES WITH ANSWERS
############################################################

# Exercise 1: Initialize a Terraform project and validate configuration
#   - Run: terraform init
#     # ANSWER: Initializes the working directory and downloads providers.
#   - Run: terraform validate
#     # ANSWER: Validates the configuration files for syntax and internal consistency.

# Exercise 2: Plan with automation options
#   - Run: terraform plan -input=false -no-color -detailed-exitcode > plan.txt
#     # ANSWER: 
#     # -input=false disables interactive prompts (good for automation).
#     # -no-color removes color codes (machine-friendly logs).
#     # -detailed-exitcode returns 0 (no changes), 1 (error), 2 (changes present).

# Exercise 3: Plugin caching
#   - Create a plugin cache directory and set plugin_cache_dir in ~/.terraformrc
#     # ANSWER: mkdir -p ~/.terraform.d/plugin-cache
#     #         echo 'plugin_cache_dir = "$HOME/.terraform.d/plugin-cache"' > ~/.terraformrc
#   - Run: terraform init (observe plugins are cached)
#     # ANSWER: Plugins are downloaded to the cache directory and reused on future inits.

# Exercise 4: Static analysis with Checkov
#   - Run: checkov -d .
#     # ANSWER: Scans Terraform code for security and compliance issues.
#   - Run: terraform plan -out=plan.binary
#   - Run: terraform show -json plan.binary > plan.json
#   - Run: checkov -f plan.json
#     # ANSWER: Scans the planned infrastructure for security issues.

# Exercise 5: Resource targeting
#   - Run: terraform apply -target=local_file.foo
#     # ANSWER: Only the resource local_file.foo is created/applied.
#   - Only foo.txt should be created
#     # ANSWER: Check the directory; only foo.txt exists, not bar.txt.

# Exercise 6: Importing existing resources
#   - Manually create a file: echo "import me" > import.txt
#     # ANSWER: This creates a file outside Terraform.
#   - Add a local_file resource for import.txt
#     # ANSWER:
#     # resource "local_file" "imported" {
#     #   filename = "${path.module}/import.txt"
#     #   content  = "import me"
#     # }
#   - Run: terraform import local_file.imported $(pwd)/import.txt
#     # ANSWER: Brings the file under Terraform management and updates state.

# Exercise 7: State management with moved blocks
#   - Rename a resource (e.g., foo to bar)
#     # ANSWER: Change resource "local_file" "foo" to resource "local_file" "bar"
#   - Add a moved block to map old to new
#     # ANSWER:
#     # moved {
#     #   from = local_file.foo
#     #   to   = local_file.bar
#     # }
#   - Run: terraform plan (resource should not be recreated)
#     # ANSWER: Terraform recognizes the move and does not destroy/recreate the resource.

# Exercise 8: Air-gapped plugin installation
#   - Use terraform providers mirror on a connected machine
#     # ANSWER: terraform providers mirror ./provider-mirror
#   - Copy mirror to air-gapped environment
#     # ANSWER: Use USB or other means to transfer the provider-mirror directory.
#   - Configure provider_installation in .terraformrc
#     # ANSWER:
#     # provider_installation {
#     #   filesystem_mirror {
#     #     path    = "./provider-mirror"
#     #     include = ["*/*"]
#     #   }
#     #   direct {
#     #     exclude = ["*/*"]
#     #   }
#     # }
#   - Run: terraform init (should use local mirror)
#     # ANSWER: Terraform initializes using only the local provider mirror, without reaching out to the internet.