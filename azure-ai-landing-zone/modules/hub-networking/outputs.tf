output "vnet_id" {
  description = "Resource ID of the hub VNet."
  value       = azurerm_virtual_network.hub.id
}

output "vnet_name" {
  description = "Name of the hub VNet."
  value       = azurerm_virtual_network.hub.name
}

output "bastion_subnet_id" {
  description = "Resource ID of AzureBastionSubnet."
  value       = azurerm_subnet.bastion.id
}

output "gateway_subnet_id" {
  description = "Resource ID of GatewaySubnet."
  value       = azurerm_subnet.gateway.id
}

output "dns_inbound_subnet_id" {
  description = "Resource ID of the DNS resolver inbound subnet."
  value       = azurerm_subnet.dns_inbound.id
}

output "dns_outbound_subnet_id" {
  description = "Resource ID of the DNS resolver outbound subnet."
  value       = azurerm_subnet.dns_outbound.id
}
