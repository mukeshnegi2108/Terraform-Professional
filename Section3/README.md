# Terraform Professional: Section 3

## Develop Collaborative Terraform Workflows

1. Manage the Terraform binary, providers, and modules using version constraints
2. Configure remote state
3. Use the Terraform workflow in automation
4. Share data across configurations and workspaces

---

# Table of Contents

1. [Terraform Modules Overview](#terraform-modules-overview)
2. [Why Use Modules?](#why-use-modules)
3. [Benefits of Using Modules](#benefits-of-using-modules)
4. [How to Choose a Terraform Module](#how-to-choose-a-terraform-module)
5. [Terraform Module Structure & Behavior](#terraform-module-structure--behavior)
6. [Using Variables in Modules](#using-variables-in-modules)
7. [Module Outputs & Cross-Project Collaboration](#module-outputs--cross-project-collaboration)
8. [Practical Steps & Best Practices](#practical-steps--best-practices)

---

## 1. Terraform Modules Overview

A **Terraform Module** is a container for multiple resources used together. Modules allow you to **centralize and reuse Terraform code**, promoting consistency and efficiency across teams.  
Modules follow the **DRY principle** (“Don’t Repeat Yourself”), reducing code duplication and improving maintainability.

---

## 2. Why Use Modules?

Without modules, organizations face several challenges:

- **Repetition of Code:** Each team writes its own Terraform code for similar resources.
- **Difficult Updates:** Provider/resource changes must be updated everywhere.
- **Lack of Standardization:** Inconsistent best practices.
- **Management Complexity:** Maintaining separate codebases is cumbersome.
- **Developer Friction:** More time spent on repetitive infrastructure code.

---

## 3. Benefits of Using Modules

- **Centralized Templates:** Standard resource templates for all teams.
- **Simplified Updates:** Change in one place, propagate everywhere.
- **Standardization:** Enforces best practices and guidelines.
- **Ease of Use:** Teams reference modules instead of writing from scratch.
- **Composable:** Combine modules for complex deployments.
- **Public Modules:** Use prebuilt modules from the Terraform Registry.

**Example Usage:**
```hcl
module "example_ec2" {
  source        = "<module-location>"
  instance_type = "t3.micro"
  name          = "team-instance"
}
```

---

## 4. How to Choose a Terraform Module

When selecting a module (e.g., EC2, IAM), consider:

- **Total Downloads:** Indicates popularity and maintenance.
- **GitHub Repository:** Check for active contributors, recent commits, and issue resolution.
- **Avoid Single-Contributor Modules:** Less likely to be maintained.
- **Documentation:** Look for clear usage, examples, and features.
- **Version History:** Frequent updates are a good sign.
- **Code Quality:** Prefer clean, professional code.
- **Community Feedback:** Stars, forks, and engagement indicate reliability.
- **HashiCorp Partner Modules:** Trusted and well-maintained.

> **Caution:**  
> Avoid untrusted modules. Always review source code to prevent security risks.

**Best Practice:**  
Use popular, actively maintained modules from reputable sources or organization-approved private modules.

---

## 5. Terraform Module Structure & Behavior

- **Module Behavior:**  
  - Some modules (e.g., EC2) work out-of-the-box.
  - Others (e.g., EKS) require additional inputs (subnet IDs, cluster names, etc.).
- **Required Inputs:**  
  - Modules may need user-provided inputs. Errors during `plan` or `apply` often mean missing inputs.
- **Module Structure:**  
  - Simple: All resources in `main.tf`.
  - Complex: Multiple submodules (e.g., IAM with user, role, policy submodules).
- **Documentation:**  
  - Always read module docs for required variables, features, usage, and outputs.
- **Environment-Specific Info:**  
  - Some modules need values unique to your environment (e.g., subnet IDs, VPC IDs).

---

## 6. Using Variables in Modules

### Why Use Variables

Hard-coded values restrict customization. Variables make modules **flexible, reusable, and adaptable**.

**Example:**
```hcl
module "ec2_instance" {
  source        = "../modules/ec2"
  instance_type = var.instance_type
}
```
- Each team can provide their own `instance_type`.

**Variable Declaration Example:**
```hcl
variable "ami" {}
variable "instance_type" {}
variable "region" {}
```

**Best Practices:**
- Use variables for nearly all arguments in professional modules.
- Organizational modules may use fewer variables, depending on needs.
- Variables enhance flexibility and usability.

---

## 7. Module Outputs & Cross-Project Collaboration

Modules can **expose outputs** for use in other resources or projects.

**Problem:**  
You cannot reference internal resources directly unless they are exposed as outputs.

**Solution:**

1. **Define Outputs in the Module**
    ```hcl
    output "instance_id" {
      value = aws_instance.my_ec2.id
    }
    ```
2. **Reference the Module Output**
    ```hcl
    resource "aws_eip" "static_ip" {
      instance = module.ec2.instance_id
    }
    ```

**Practical Example:**
- Module creates an EC2 instance.
- Root module/team folder calls the EC2 module and creates an Elastic IP.
- Use the module output `instance_id` to associate the Elastic IP with the EC2 instance.

---

## 8. Practical Steps & Best Practices

### Practical Steps

1. **Initialize the module**
    ```bash
    terraform init
    ```
2. **Plan your deployment**
    ```bash
    terraform plan
    ```
3. **Apply the module**
    ```bash
    terraform apply -auto-approve
    ```
4. **Destroy resources (after testing)**
    ```bash
    terraform destroy -auto-approve
    ```

### Best Practices

- Use modules to standardize infrastructure and reduce repetitive code.
- Always check module version compatibility.
- Provide required input variables for modules that need environment-specific details.
- Explore examples provided in the module documentation for correct usage.
- Use variables and outputs to maximize flexibility and collaboration.

---

**Summary:**  
Terraform modules are essential for scalable, maintainable, and collaborative infrastructure as code. Use variables and outputs to maximize flexibility, and always choose well-maintained modules from reputable sources.