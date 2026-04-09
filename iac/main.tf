# ---------------------------------------------------------------------------------------------------------------------
# DATA SOURCES 
# ---------------------------------------------------------------------------------------------------------------------
data "azurerm_client_config" "current" {}

# ---------------------------------------------------------------------------------------------------------------------
# RESOURCE GROUP
# ---------------------------------------------------------------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.govtest_resource_group_name
  location = var.govtest_location
  tags     = var.tags
}

# ---------------------------------------------------------------------------------------------------------------------
# VIRTUAL NETWORK & SUBNET (Private Endpoint)
# ---------------------------------------------------------------------------------------------------------------------
resource "azurerm_virtual_network" "vnet" {
  name                = "${var.govtest_service_name}-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "private_endpoint_subnet" {
  name                 = "private-endpoint-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]

  private_endpoint_network_policies_enabled  = false
}

# ---------------------------------------------------------------------------------------------------------------------
# KEY VAULT
# ---------------------------------------------------------------------------------------------------------------------
resource "azurerm_key_vault" "kv" {
  name                        = var.govtest_key_vault_name
  location                    = azurerm_resource_group.rg.location
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  enabled_for_disk_encryption = true
  soft_delete_retention_days  = 7
  purge_protection_enabled    = true
  public_network_access_enabled = false
  enable_rbac_authorization   = true
  tags                        = var.tags
}

# ---------------------------------------------------------------------------------------------------------------------
# PRIVATE ENDPOINT & PRIVATE DNS
# ---------------------------------------------------------------------------------------------------------------------
resource "azurerm_private_endpoint" "kv_pe" {
  name                = "${var.govtest_service_name}-kv-pe"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "kv-connection"
    private_connection_resource_id = azurerm_key_vault.kv.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  depends_on = [azurerm_key_vault.kv]
}

resource "azurerm_private_dns_zone" "kv_dns" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv_dns_link" {
  name                  = "kv-dns-link"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.kv_dns.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}

resource "azurerm_private_dns_zone_group" "kv_dns_group" {
  name                = "kv-dns-zone-group"
  private_endpoint_id = azurerm_private_endpoint.kv_pe.id

  private_dns_zone_ids = [azurerm_private_dns_zone.kv_dns.id]
}

# ---------------------------------------------------------------------------------------------------------------------
# DIAGNOSTIC SETTINGS (Log Analytics)
# ---------------------------------------------------------------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "kv_logs" {
  name                       = "kv-diagnostics"
  target_resource_id         = azurerm_key_vault.kv.id
  log_analytics_workspace_id = var.law_id

  log {
    category = "AuditEvent"
    enabled  = true
    retention_policy {
      enabled = false
    }
  }

  depends_on = [azurerm_key_vault.kv]
}

# ---------------------------------------------------------------------------------------------------------------------
# USER ASSIGNED MANAGED IDENTITY
# ---------------------------------------------------------------------------------------------------------------------
resource "azurerm_user_assigned_identity" "app_identity" {
  name                = "${var.govtest_service_name}-identity"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# ---------------------------------------------------------------------------------------------------------------------
# ROLE ASSIGNMENTS
# ---------------------------------------------------------------------------------------------------------------------
# Application Identity can read secrets
resource "azurerm_role_assignment" "app_kv_reader" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app_identity.principal_id
}

# Terraform deployer can manage Key Vault secrets
resource "azurerm_role_assignment" "tf_deployer_admin" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Example secret (placeholder)
resource "azurerm_key_vault_secret" "example_secret" {
  name         = "db-admin-password"
  value        = "PLACEHOLDER_SECRET_VALUE"
  key_vault_id = azurerm_key_vault.kv.id
}