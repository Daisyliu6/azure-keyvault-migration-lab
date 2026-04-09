variable "govtest_subscription_id" {
  description = "The Azure Subscription ID"
  type        = string
}

variable "govtest_location" {
  description = "The Azure Region"
  type        = string
  default     = "Australia East"
}

variable "govtest_resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "govtest_key_vault_name" {
  description = "Name of the Key Vault"
  type        = string
}

variable "govtest_service_name" {
  description = "The name of the service using the identity"
  type        = string
}

variable "tags" {
  type = map(string)
}

variable "law_id" {
  description = "Log Analytics Workspace ID for diagnostics"
  type = string
}