output "bastion_id" {
  description = "Resource ID of the Bastion host."
  value       = azurerm_bastion_host.this.id
}

output "public_ip_address" {
  description = "Public IP address of the Bastion host."
  value       = azurerm_public_ip.this.ip_address
}
