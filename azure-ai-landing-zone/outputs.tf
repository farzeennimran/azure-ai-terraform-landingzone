###############################################################################
# Hub outputs
###############################################################################

output "hub_resource_group_name" {
  description = "Name of the hub resource group."
  value       = azurerm_resource_group.hub.name
}

output "hub_vnet_id" {
  description = "Resource ID of the hub virtual network."
  value       = module.hub_networking.vnet_id
}

output "hub_subnet_ids" {
  description = "Map of hub subnet IDs."
  value = {
    bastion      = module.hub_networking.bastion_subnet_id
    gateway      = module.hub_networking.gateway_subnet_id
    dns_inbound  = module.hub_networking.dns_inbound_subnet_id
    dns_outbound = module.hub_networking.dns_outbound_subnet_id
  }
}

output "bastion_id" {
  description = "Resource ID of the Azure Bastion host (null if not deployed)."
  value       = one(module.bastion[*].bastion_id)
}

output "vpn_gateway_id" {
  description = "Resource ID of the VPN Gateway (null if not deployed)."
  value       = one(module.vpn_gateway[*].gateway_id)
}

output "dns_resolver_inbound_ip" {
  description = "Inbound endpoint IP of the DNS Private Resolver."
  value       = module.dns_private_resolver.inbound_endpoint_ip
}

output "private_dns_zone_ids" {
  description = "Map of private DNS zone IDs keyed by short name."
  value       = module.private_dns_zones.zone_ids
}

###############################################################################
# Spoke outputs
###############################################################################

output "spoke_resource_group_name" {
  description = "Name of the spoke resource group."
  value       = azurerm_resource_group.spoke.name
}

output "spoke_vnet_id" {
  description = "Resource ID of the spoke virtual network."
  value       = module.spoke_networking.vnet_id
}

output "spoke_subnet_ids" {
  description = "Map of spoke subnet IDs."
  value = {
    agent            = module.spoke_networking.agent_subnet_id
    private_endpoint = module.spoke_networking.private_endpoint_subnet_id
    jumpbox          = module.spoke_networking.jumpbox_subnet_id
  }
}

output "openai_endpoint" {
  description = "Azure OpenAI account endpoint."
  value       = module.openai.endpoint
}

output "openai_id" {
  description = "Azure OpenAI account resource ID."
  value       = module.openai.resource_id
}

output "ai_foundry_hub_id" {
  description = "Resource ID of the AI Foundry hub."
  value       = module.ai_foundry.hub_id
}

output "ai_foundry_project_id" {
  description = "Resource ID of the AI Foundry project."
  value       = module.ai_foundry.project_id
}

output "private_endpoint_ids" {
  description = "Map of spoke private endpoint IDs keyed by target."
  value       = { for k, pe in module.private_endpoint : k => pe.id }
}

###############################################################################
# Peering outputs
###############################################################################

output "peering_ids" {
  description = "Hub<->spoke peering IDs."
  value = {
    hub_to_spoke = module.hub_to_spoke_peering.id
    spoke_to_hub = module.spoke_to_hub_peering.id
  }
}
