output "hub_id" {
  description = "Resource ID of the AI Foundry hub."
  value       = azurerm_ai_foundry.this.id
}

output "hub_name" {
  description = "Name of the AI Foundry hub."
  value       = azurerm_ai_foundry.this.name
}

output "project_id" {
  description = "Resource ID of the AI Foundry project."
  value       = azurerm_ai_foundry_project.this.id
}

output "project_name" {
  description = "Name of the AI Foundry project."
  value       = azurerm_ai_foundry_project.this.name
}

output "hub_principal_id" {
  description = "Principal ID of the hub's system-assigned identity."
  value       = azurerm_ai_foundry.this.identity[0].principal_id
}

output "storage_account_id" {
  description = "Resource ID of the backing storage account."
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Name of the backing storage account."
  value       = azurerm_storage_account.this.name
}

output "key_vault_id" {
  description = "Resource ID of the backing key vault."
  value       = azurerm_key_vault.this.id
}

output "key_vault_name" {
  description = "Name of the backing key vault."
  value       = azurerm_key_vault.this.name
}
