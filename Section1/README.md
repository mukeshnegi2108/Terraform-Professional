# Terraform Professional: Section 1

A comprehensive guide to advanced Terraform concepts, including string handling, data types, meta-arguments, validation, and dynamic resource creation.

---

## Table of Contents

1. [String Handling in Terraform](#1-string-handling-in-terraform)
    - [Coded Strings and Escape Sequences](#11-coded-strings-and-escape-sequences)
    - [Here-Doc Strings](#12-here-doc-strings)
    - [Types of Here-Docs](#types-of-here-docs)
    - [Practical Use Cases](#practical-use-cases)
2. [Data Types in Terraform](#2-data-types-in-terraform)
    - [List](#21-list)
    - [Set](#22-set)
    - [Map](#23-map)
    - [Nested Types](#24-nested-types)
3. [Working with Nested Data](#3-working-with-nested-data)
4. [Data Sources](#4-data-sources)
5. [Input Validation and Preconditions](#5-input-validation-and-preconditions)
    - [Input Variable Validation](#51-input-variable-validation)
    - [Preconditions & Postconditions](#52-preconditions--postconditions)
6. [Meta Arguments and Lifecycle Management](#6-meta-arguments-and-lifecycle-management)
    - [Meta Arguments](#61-meta-arguments)
    - [Lifecycle Arguments](#62-lifecycle-arguments)
7. [Sensitive Data Handling](#7-sensitive-data-handling)
8. [Advanced Collection Handling](#8-advanced-collection-handling)
    - [for_each](#81-for_each)
    - [Conditional Expressions](#82-conditional-expressions)
    - [For Expressions](#83-for-expressions)
    - [CSV Decode](#84-csv-decode)
    - [Advanced For Expressions](#85-advanced-for-expressions)
    - [Nested Loops](#86-nested-loops)
9. [Templates](#9-templates)
10. [Check Blocks](#10-check-blocks)
11. [Vault Provider](#11-vault-provider)
12. [Creating Multiple Resources from CSV](#12-creating-multiple-resources-from-csv)
13. [Summary](#13-summary)

---

## 1. String Handling in Terraform

### 1.1 Coded Strings and Escape Sequences

- Strings are enclosed in double quotes.
- Use escape sequences for special characters:
  - `\"` for double quotes
  - `\\` for backslash
  - `\n` for newline
  - `\t` for tab

**Example:**
```hcl
content = "Name: \"Alice\"\nPath: C:\\Users\\Alice"
```

### 1.2 Here-Doc Strings

- Multi-line string literals for scripts, configs, JSON, etc.
- Format:
  ```hcl
  content = <<EOT
  Line one
  Line two
  EOT
  ```
- Improves readability for long, multi-line content.

#### Types of Here-Docs

- **Basic (`<<EOT`)**: Preserves all whitespace and indentation.
- **Indented (`<<-EOT`)**: Strips common leading whitespace for cleaner output.

**Example:**
```hcl
content = <<-EOT
    Line one
      Line two
    Line three
EOT
```

#### Practical Use Cases

- EC2 user data scripts
- IAM policies
- Structured config files

---

## 2. Data Types in Terraform

### 2.1 List

- Ordered, allows duplicates.
- Use square brackets: `["a", "b", "c"]`
- Indexed from 0.

### 2.2 Set

- Unordered, unique elements only.
- Use: `set(string)`

### 2.3 Map

- Key-value pairs, unordered.
- Use curly braces: `{ key = "value" }`

### 2.4 Nested Types

- **List of Lists**: `list(list(string))`
- **List of Maps**: `list(map(string))`
- **Map of Maps**: `map(map(string))`
- **Map of Lists**: `map(list(string))`
- **List of Objects**: `list(object({ ... }))`

#### Example: List of Objects
```hcl
variable "servers" {
  type = list(object({
    name = string
    tags = map(string)
  }))
}
```

---

## 3. Working with Nested Data

- Use `length()` for outer structure size.
- Index lists numerically, maps by key.
- Reference nested values: `var.list_of_maps[0]["email"]`, `var.map_of_maps["dev"]["instance_type"]`, `var.list_of_objects[0].name`

---

## 4. Data Sources

- Use `data` blocks to fetch external information (cloud, files, etc.).
- Do not create resources, only read data.
- Use filters to narrow results.
- Example:
  ```hcl
  data "aws_instance" "foo" {
    filter {
      name   = "tag:team"
      values = ["production"]
    }
  }
  ```

---

## 5. Input Validation and Preconditions

### 5.1 Input Variable Validation

- Enforce rules on variable values.
- Example:
  ```hcl
  variable "db_password" {
    type = string
    validation {
      condition     = length(var.db_password) >= 12
      error_message = "Password must be at least 12 characters."
    }
  }
  ```

### 5.2 Preconditions & Postconditions

- Add checks before/after resource creation.
- Example:
  ```hcl
  lifecycle {
    precondition {
      condition     = ...
      error_message = ...
    }
    postcondition {
      condition     = ...
      error_message = ...
    }
  }
  ```

---

## 6. Meta Arguments and Lifecycle Management

### 6.1 Meta Arguments

- `count`, `for_each`, `depends_on`, `provider`, `lifecycle`

### 6.2 Lifecycle Arguments

- **ignore_changes**: Ignore manual changes to specified attributes.
- **create_before_destroy**: Avoid downtime by creating new before destroying old.
- **prevent_destroy**: Prevent accidental deletion.
- **replace_triggered_by**: Force replacement when referenced item changes.

---

## 7. Sensitive Data Handling

- Use `sensitive = true` to redact output in CLI/logs.
- Does **not** hide values in state files—secure state files separately.

---

## 8. Advanced Collection Handling

### 8.1 for_each

- Use with sets/maps for multiple resources.
- Example:
  ```hcl
  resource "aws_iam_user" "this" {
    for_each = var.user_names
    name     = each.value
  }
  ```

### 8.2 Conditional Expressions

- Ternary: `condition ? true_value : false_value`
- Example:
  ```hcl
  instance_type = var.env == "prod" ? "m5.large" : "t2.micro"
  ```

### 8.3 For Expressions

- Transform collections.
- Example:
  ```hcl
  output "upper_case_names" {
    value = [for name in var.user_names : upper(name)]
  }
  ```

### 8.4 CSV Decode

- Use `csvdecode(file("file.csv"))` to convert CSV to list of maps.

### 8.5 Advanced For Expressions

- Iterate with index/key, filter, transform, output as list or map.

### 8.6 Nested Loops

- Use nested `for` for combinations.
- Flatten with `flatten()`, deduplicate with `distinct()`.

---

## 9. Templates

- Use `.tpl` files and `templatefile()` for dynamic file generation.
- Example:
  ```hcl
  templatefile("nginx.conf.tpl", { port = 80, server_name = "prod" })
  ```

---

## 10. Check Blocks

- Validate infrastructure independently of resource lifecycle.
- Use for monitoring, budget warnings, etc.
- Example:
  ```hcl
  check "website_checker" {
    data "http" "example" {
      url = "https://google.com"
    }
    assert {
      condition     = data.http.example.status_code == 200
      error_message = "Website is not running."
    }
  }
  ```

---

## 11. Vault Provider

- Integrate with HashiCorp Vault for secrets management.
- Remember: secrets fetched are stored in state files.

---

## 12. Creating Multiple Resources from CSV

- Use `csvdecode` to read CSV, transform to map for `for_each`.
- Example:
  ```hcl
  locals {
    instances = csvdecode(file("instances.csv"))
    transformed = { for inst in local.instances : inst.instance_id => inst }
  }
  resource "aws_instance" "example" {
    for_each      = local.transformed
    ami           = each.value.ami
    instance_type = each.value.instance_type
    tags = { Name = each.value.instance_id }
  }
  ```

---

## 13. Summary

This guide covers advanced Terraform features for robust, maintainable, and production-ready infrastructure as code. Use the above patterns and best practices to ensure clarity, security, and flexibility in your Terraform projects.

---