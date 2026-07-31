output "vm_id" {
  description = "Resource ID of the jump box VM."
  value       = azurerm_linux_virtual_machine.this.id
}

output "private_ip_address" {
  description = "Private IP address of the jump box."
  value       = azurerm_network_interface.this.private_ip_address
}
