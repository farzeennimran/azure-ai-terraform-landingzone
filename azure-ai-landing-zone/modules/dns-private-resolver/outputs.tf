output "resolver_id" {
  description = "Resource ID of the DNS Private Resolver."
  value       = azurerm_private_dns_resolver.this.id
}

output "inbound_endpoint_ip" {
  description = "Inbound endpoint private IP (use as spoke DNS server)."
  value       = local.inbound_ip
}

output "outbound_endpoint_id" {
  description = "Resource ID of the outbound endpoint."
  value       = azurerm_private_dns_resolver_outbound_endpoint.this.id
}

output "forwarding_ruleset_id" {
  description = "Resource ID of the DNS forwarding ruleset."
  value       = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
}
