output "vnet_id" {
  description = "Resource ID of the spoke VNet."
  value       = azurerm_virtual_network.spoke.id
}

output "vnet_name" {
  description = "Name of the spoke VNet."
  value       = azurerm_virtual_network.spoke.name
}

output "agent_subnet_id" {
  description = "Resource ID of the delegated Foundry Agent Service subnet."
  value       = azurerm_subnet.agent.id
}

output "private_endpoint_subnet_id" {
  description = "Resource ID of the private endpoint subnet."
  value       = azurerm_subnet.private_endpoint.id
}

output "jumpbox_subnet_id" {
  description = "Resource ID of the jump box subnet."
  value       = azurerm_subnet.jumpbox.id
}
