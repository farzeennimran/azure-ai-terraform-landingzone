variable "name" {
  description = "Name of the Azure AI Foundry hub."
  type        = string
}

variable "project_name" {
  description = "Name of the Azure AI Foundry project."
  type        = string
}

variable "location" {
  description = "Azure region for the hub and its backing resources."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the resources in."
  type        = string
}

variable "public_network_access" {
  description = "Public network access for the hub. Possible values: Enabled, Disabled."
  type        = string
  default     = "Disabled"
}

variable "storage_public_network_access_enabled" {
  description = "Whether public network access is enabled on the backing storage account."
  type        = bool
  default     = false
}

variable "key_vault_public_network_access" {
  description = "Whether public network access is enabled on the backing key vault."
  type        = bool
  default     = false
}

variable "key_vault_sku_name" {
  description = "SKU of the backing key vault."
  type        = string
  default     = "standard"
}

variable "storage_account_tier" {
  description = "Tier of the backing storage account."
  type        = string
  default     = "Standard"
}

variable "storage_account_replication_type" {
  description = "Replication type of the backing storage account."
  type        = string
  default     = "LRS"
}

variable "soft_delete_retention_days" {
  description = "Key vault soft-delete retention in days."
  type        = number
  default     = 7
}

variable "tags" {
  description = "Tags applied to all resources in the module."
  type        = map(string)
  default     = {}
}
