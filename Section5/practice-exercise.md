# Terraform Professional: Section 5 - Practice Exercises

---

## 1. HCP Terraform Organization & Workspace

### Task: Create an Organization, Project, and Workspace
**Description:**  
Set up a new Organization, Project, and Workspace in HCP Terraform.

**Solution:**
1. Log in to [HCP Terraform](https://app.terraform.io/).
2. Click **Create new organization** and provide a name.
3. Inside the organization, click **Projects** → **Create project** (e.g., "DevOps").
4. Inside the project, click **New workspace** and follow the prompts.

---

## 2. Version Control Workflow

### Task: Connect a Workspace to a GitHub Repository
**Description:**  
Link a workspace to a GitHub repo and trigger a plan on code push.

**Solution:**
1. In your workspace, select **Connect to VCS**.
2. Authorize GitHub and select your repository.
3. Push a change to the repo (e.g., update `main.tf`).
4. HCP Terraform will automatically run `terraform plan`.

---

## 3. CLI-Driven Workflow

### Task: Use the CLI-Driven Workflow with HCP Terraform
**Description:**  
Run Terraform commands locally but execute remotely in HCP Terraform.

**Solution:**
1. Install the [Terraform CLI](https://developer.hashicorp.com/terraform/downloads).
2. Authenticate with HCP Terraform:
   ```sh
   export TFE_TOKEN=<your-api-token>
   ```
3. In your project directory:
   ```sh
   terraform login
   terraform init
   terraform plan
   terraform apply
   ```
   - The plan and apply will execute remotely in HCP Terraform.

---

## 4. Variable Sets

### Task: Create and Apply a Variable Set
**Description:**  
Create a variable set for AWS credentials and apply it to multiple workspaces.

**Solution:**
1. In HCP Terraform, go to **Variable sets**.
2. Click **Create variable set**.
3. Add variables (e.g., `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`), mark as sensitive.
4. Attach the variable set to desired workspaces or projects.

---

## 5. Workspace Variable Override

### Task: Override a Variable in a Workspace
**Description:**  
Override a variable from a variable set at the workspace level.

**Solution:**
1. Go to the workspace’s **Variables** tab.
2. Add a variable with the same name as in the variable set (e.g., `AWS_REGION`).
3. The workspace value will override the variable set value for this workspace.

---

## 6. Sentinel Policy Enforcement

### Task: Attach a Sentinel Policy to a Workspace
**Description:**  
Enforce a policy that requires all EC2 instances to have a `Name` tag.

**Solution:**
1. Write a Sentinel policy (example):
    ```hcl
    import "tfplan/v2" as tfplan

    main = rule {
      all tfplan.resources.aws_instance as _, instances {
        all instances as _, inst {
          "Name" in inst.applied.tags
        }
      }
    }
    ```
2. In HCP Terraform, go to **Policies** → **Create policy set**.
3. Upload your policy and attach it to the workspace.
4. Set enforcement mode (e.g., Hard Mandatory).

---

## 7. Compare Local CLI vs HCP Terraform

### Task: List Three Key Differences
**Solution:**
- **State Management:** Local CLI uses local files; HCP Terraform manages state remotely.
- **Variable Management:** Local uses `.tfvars`; HCP uses workspace/variable sets.
- **Execution:** Local runs on your machine; HCP runs in the cloud with audit/history.

---

## 8. Cost Estimation

### Task: Enable Cost Estimation for a Workspace
**Description:**  
Enable cost estimation and review the output before applying changes.

**Solution:**
1. In your workspace settings, ensure cost estimation is enabled.
2. On each plan, review the **Cost Estimate** tab before clicking **Confirm & Apply**.

---

## 9. Practical Workflow

### Task: End-to-End HCP Terraform Workflow
**Description:**  
Summarize the steps to deploy infrastructure using HCP Terraform with VCS integration.

**Solution:**
1. Push Terraform code to your GitHub repo.
2. HCP Terraform workspace (linked to repo) detects the change.
3. HCP runs `terraform plan` and shows the plan and cost estimate.
4. Review and approve the plan in the GUI.
5. HCP applies the changes and updates state.

---

## 10. Best Practices

### Task: List Three Best Practices for HCP Terraform Usage
**Solution:**
- Use variable sets for shared credentials and settings.
- Always review and approve plans in the GUI for auditability.
- Use Sentinel policies for compliance and governance