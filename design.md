# design.md

## 1. Overview

This design demonstrates a secure approach to migrate application secrets from LastPass to Azure Key Vault (KV) and enable secure consumption by both Azure-hosted workloads and Azure DevOps pipelines. All secrets are represented as placeholders for demonstration purposes.

---

## 2. Secret Migration from LastPass to Azure Key Vault

* **Export secrets** from LastPass using CLI or secure export.
* **Inject into Key Vault** after Terraform deployment using Azure CLI or PowerShell:

  ```bash
  az keyvault secret set --vault-name <kv-name> --name db-admin-password --value "<lastpass-secret>"
  ```
* **Terraform handles** the creation of Key Vault, managed identity, and access policies; it does **not** store real secrets.
* Migration ensures secrets are not hardcoded and remain confidential.

---

## 3. Terraform-Based Key Vault Design

* **Resource Group**: contains all resources.
* **Key Vault**: RBAC-enabled, private endpoint, soft-delete (7 days), purge protection enabled, public access disabled.
* **Managed Identity**: user-assigned identity granted `Key Vault Secrets User` role.
* **Role Assignments**: Terraform deployer granted `Key Vault Secrets Officer` role for management.
* **Example Secret**: placeholder (`db-admin-password`) demonstrates structure without revealing sensitive values.
* **Diagnostics**: Key Vault audit logs sent to Log Analytics (optional).

---

## 4. Secure Application Consumption

* Workloads use **managed identity** to authenticate to Key Vault.
* Secrets retrieved via **Azure SDK or CLI**; injected into environment variables.
* Secrets are **never logged in plaintext**, ensuring confidentiality.
* Example:

  ```bash
  az keyvault secret show --name db-admin-password --vault-name <kv-name> --query value -o tsv
  ```

---

## 5. Azure DevOps Secure Access

* Pipeline authenticates via a **service connection placeholder**.
* Use **AzureKeyVault@2** task to retrieve secrets securely.
* Inject secrets as **environment variables** for deployment scripts:

  ```yaml
  - script: ./deploy-app.sh --db-pwd "$DB_PASSWORD"
    env:
      DB_PASSWORD: $(db-admin-password)
  ```
* Secrets are **not exposed in YAML or pipeline logs**.

---

## 6. Assumptions, Trade-offs, and Limitations

* No live Azure deployment; placeholders are used.
* Terraform manages **resources and permissions only**.
* Private endpoint + RBAC increase security but add configuration complexity.
* Multi-secret automation, rotation, and dynamic updates are out of scope for this demonstration.

---

## 7. Summary

This design satisfies the assignment requirements:

* Secure Key Vault design with RBAC and private endpoint.
* Least-privilege managed identity for application access.
* Secure DevOps pipeline secret consumption without hardcoding.
* Clear migration plan from LastPass to Key Vault.

---

