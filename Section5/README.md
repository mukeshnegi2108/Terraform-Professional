# Terraform Professional: Section 5

**This Sction provides a comprehensive overview of HashiCorp Cloud Platform (HCP) Terraform, covering its core concepts, organizational structure, workflows (GUI, VCS, and CLI-driven), variable management, policy enforcement with Sentinel, and practical recommendations for production use. This section is designed to help you understand how to leverage HCP Terraform for collaborative, automated, and scalable infrastructure management in both learning and real-world environments.**

## Table of Contents

1. [Overview: HCP Terraform](#overview-hcp-terraform)
2. [Core Concepts & Structure](#core-concepts--structure)
    - [Organization](#organization)
    - [Project](#project)
    - [Workspace](#workspace)
    - [Registry](#registry)
3. [Workflows](#workflows)
    - [Version Control Workflow](#version-control-workflow)
    - [CLI-Driven Workflow](#cli-driven-workflow)
4. [Variables & Variable Sets](#variables--variable-sets)
5. [Sentinel: Policy as Code](#sentinel-policy-as-code)
6. [Pricing & Recommendations](#pricing--recommendations)
7. [Key Differences: Local CLI vs HCP Terraform](#key-differences-local-cli-vs-hcp-terraform)
8. [Summary](#summary)

---

## Overview: HCP Terraform

**HCP Terraform** (formerly Terraform Cloud) is a cloud-based platform for managing infrastructure with Terraform, offering a GUI and automation features that complement the CLI.

**Key Features:**
- Workspaces for environment isolation
- Git integration for automated code fetch and runs
- Plan & Apply via GUI
- Cost estimation before apply
- Run history and auditing
- Private module registry
- Compliance and usage monitoring

---

## Core Concepts & Structure

### Organization

- Top-level entity for collaboration, billing, and settings.
- Users can belong to multiple organizations.

### Project

- Logical grouping of related workspaces (e.g., by team or function).
- Simplifies management, ownership, and governance.

### Workspace

- Equivalent to a project folder in local Terraform.
- Contains Terraform code, variables, and manages state.
- Linked to VCS (GitHub, GitLab, Bitbucket, Azure DevOps) or used with CLI/API-driven workflows.

### Registry

- Private registry for organization-specific modules and providers.

---

## Workflows

### Version Control Workflow

1. **Create a Git repository** with Terraform code (e.g., `ec2.tf`).
2. **Link a workspace** in HCP Terraform to the repository.
3. **Configure variables** (e.g., AWS credentials, region) in the workspace.
4. **Execution:**
    - HCP fetches code from VCS.
    - Runs `terraform plan` automatically.
    - Review plan, cost estimation, and confirm apply.
    - Infrastructure is created/updated in the cloud.
5. **Benefits:**
    - Automated, auditable, and GUI-driven.
    - No manual CLI commands required.

### CLI-Driven Workflow

- **Purpose:** For users preferring local CLI but want remote execution and state management.
- **How it works:**
    1. Link local directory to HCP workspace.
    2. Run `terraform plan`/`apply` locally; execution happens remotely in HCP.
    3. Output is streamed to your terminal.
- **Key Points:**
    - No need to upload files manually.
    - Workspace variables (e.g., AWS credentials) must be set in HCP.
    - Centralized state and management, familiar CLI experience.

---

## Variables & Variable Sets

### Variable Sets

- Centralized collections of variables applied to multiple workspaces or projects.
- **Benefits:**
    - Consistency and reduced redundancy.
    - Updates propagate automatically to all linked workspaces.
- **Types:**
    - Terraform variables
    - Environment variables (e.g., credentials, regions)
- **Overriding:** Workspace-level variables override variable set values for that workspace.

---

## Sentinel: Policy as Code

- **Sentinel** is a policy-as-code framework for enforcing rules on Terraform runs.
- **How it works:**
    - Policies define rules (e.g., require EC2 tags).
    - Policies are grouped into Policy Sets and attached to workspaces.
    - Enforcement modes: Hard Mandatory, Soft Mandatory, Advisory.
- **Requirements:** Paid HCP plan.
- **Limitations:** Only enforces infrastructure-as-code; cannot block manual changes outside Terraform.
- **Practical Note:** Sentinel is rarely used extensively in production; many organizations manage compliance without it.

---

## Pricing & Recommendations

- **Free tier:** Up to 500 resources/month.
- **Paid tiers:** Advanced features (audit logging, higher limits, Sentinel).
- **Recommendation:**
    - HCP Terraform is ideal for learning production workflows and automation.
    - CLI is preferred for personal projects due to cost and simplicity.
    - Experience with HCP is valuable for organizations using automated pipelines and CI/CD.

---

## Key Differences: Local CLI vs HCP Terraform

| Component      | Local CLI         | HCP Terraform                |
| -------------- | ---------------- | ---------------------------- |
| Configuration  | On disk          | Fetched from VCS             |
| Variables      | `.tfvars` file   | Workspace/variable sets      |
| State          | Local file       | Managed at workspace level   |
| Credentials    | Env/shell        | Stored as sensitive variables|

---

## Summary

HCP Terraform provides a cloud-based, collaborative, and organized approach to managing Terraform projects with integrated state management, version control, variable sets, and team governance. Its hierarchical structure (**Organization → Project → Workspace**) and support for both GUI and CLI workflows make it suitable for both individuals and teams, with advanced features available for enterprise