output "govtest_key_vault_name" {
  description = "The name of the Key Vault"
  value       = azurerm_key_vault.kv.name
}

output "govtest_key_vault_uri" {
  description = "The URI of the Key Vault for application consumption"
  value       = azurerm_key_vault.kv.vault_uri
}

output "govtest_managed_identity_principal_id" {
  description = "The Principal ID of the created Managed Identity"
  value       = azurerm_user_assigned_identity.app_identity.principal_id
}

output "govtest_managed_identity_name" {
  description = "The name of the created Managed Identity"
  value       = azurerm_user_assigned_identity.app_identity.name
}