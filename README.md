# README.md

## Project Overview

This repository demonstrates a secure Azure Key Vault design and usage pattern, showing how to migrate application secrets from LastPass and consume them securely in both Azure workloads and Azure DevOps pipelines.

The repository includes:

```
/
├── azure-pipelines.yml
├── README.md
├── design.md
└── iac/
```

---

## Repository Structure

* **iac/** – Terraform code to deploy Azure resources:

  * Resource Group
  * Azure Key Vault (RBAC-enabled, private endpoint)
  * User-assigned Managed Identity
  * Role assignments
  * Example placeholder secret
  * Optional diagnostic settings (Log Analytics)

* **azure-pipelines.yml** – Azure DevOps pipeline demonstrating:

  * Service connection authentication (placeholder)
  * Secure retrieval of Key Vault secret
  * Usage of secret in deployment script
  * Environment variable injection to avoid logging secrets

* **design.md** – Short design note explaining secret migration, secure access patterns, and assumptions.

---

## How to Use

1. **Terraform**

   * Navigate to `iac/` folder.
   * Update `terraform.tfvars` or variables as needed (placeholders used for demonstration).
   * Initialize and apply Terraform:

     ```bash
     terraform init
     terraform apply
     ```
   * Outputs provide:

     * Key Vault name and URI
     * Managed identity name and principal ID

2. **Secrets**

   * Secrets are **not hardcoded** in Terraform.
   * After deployment, inject actual secrets from LastPass into Key Vault using Azure CLI or PowerShell:

     ```bash
     az keyvault secret set --vault-name <kv-name> --name db-admin-password --value "<lastpass-secret>"
     ```

3. **Azure DevOps Pipeline**

   * Configure pipeline with a service connection placeholder.
   * Secrets retrieved via `AzureKeyVault@2` task and injected as environment variables for scripts.
   * Example usage:

     ```yaml
     - script: ./deploy-app.sh --db-pwd "$DB_PASSWORD"
       env:
         DB_PASSWORD: $(db-admin-password)
     ```

---

## Security Notes

* Managed Identity ensures **least-privilege access** to Key Vault.
* Key Vault uses **RBAC, private endpoint, and soft-delete/purge protection**.
* DevOps pipeline **never exposes secrets** in YAML or logs.
* Terraform only manages **resource structure and access**, not real secrets.




