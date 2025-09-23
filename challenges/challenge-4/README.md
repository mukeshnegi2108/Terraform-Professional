## Challenge 4: Module Development

This challenge focuses on **Domain 4** concepts and tests your ability to develop, structure, and use Terraform modules effectively in collaborative environments.

### Scenario
You're leading the infrastructure team at a growing company that needs to standardize their Terraform code across multiple teams and environments. You need to create reusable modules, implement proper module versioning, and establish patterns for cross-team collaboration.

### Learning Objectives
By completing this challenge, you will demonstrate:
- Designing and structuring Terraform modules
- Implementing module versioning and publishing
- Using modules across different environments
- Sharing data between modules and configurations
- Creating module documentation and examples
- Testing modules thoroughly
- Implementing module best practices

### Prerequisites
- AWS CLI configured with appropriate permissions
- Terraform CLI 1.5+ installed
- Understanding of module concepts
- Git repository for module versioning

---

## Tasks

### Task 1: Core Module Development

**Objective:** Create a comprehensive VPC module with full functionality.

1. **Module Structure:**
   ```
   modules/vpc/
   ├── main.tf
   ├── variables.tf
   ├── outputs.tf
   ├── versions.tf
   └── README.md
   ```

2. **VPC Module Features:**
   - Configurable number of AZs
   - Public/private subnet creation
   - NAT Gateway management
   - Route table associations
   - Security group creation
   - Flexible CIDR calculations

3. **Module Interface:**
   - Well-defined input variables
   - Comprehensive outputs
   - Input validation
   - Default values where appropriate

### Task 2: Module Composition

**Objective:** Create higher-level modules that compose multiple smaller modules.

1. **Application Module:**
   - Uses VPC module
   - Adds compute resources
   - Includes monitoring setup
   - Integrates security policies

2. **Environment Module:**
   - Composes multiple application modules
   - Handles environment-specific configuration
   - Manages shared resources

### Task 3: Module Versioning and Registry

**Objective:** Implement proper module versioning and distribution.

1. **Version Management:**
   - Semantic versioning
   - Git tags for releases
   - Changelog maintenance
   - Breaking change documentation

2. **Module Registry:**
   - Private module registry setup
   - Module publishing process
   - Version constraints in usage
   - Upgrade procedures

### Task 4: Cross-Module Data Sharing

**Objective:** Implement patterns for sharing data between modules and configurations.

1. **Output Propagation:**
   - Chain module outputs
   - Selective output exposure
   - Output documentation

2. **Data Sources:**
   - Resource discovery patterns
   - Tag-based lookups
   - Parameter store integration

### Task 5: Module Testing Strategy

**Objective:** Implement comprehensive testing for modules.

1. **Unit Tests:**
   - Test individual modules
   - Validate resource creation
   - Test input validation

2. **Integration Tests:**
   - Test module combinations
   - End-to-end scenarios
   - Multi-environment testing

### Time Estimate
3-4 hours for experienced users, 5-6 hours for beginners.