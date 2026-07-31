subscription_id = "00000000-0000-0000-0000-000000000000"
org             = "bh"
environment     = "prd"
location        = "UAE North"

###############################################################################
# Hub network (subnet names AzureBastionSubnet / GatewaySubnet are fixed)
###############################################################################
hub_vnet_address_space     = ["10.0.0.0/24"]
bastion_subnet_prefix      = "10.0.0.0/26"
gateway_subnet_prefix      = "10.0.0.64/27"
dns_inbound_subnet_prefix  = "10.0.0.96/28"
dns_outbound_subnet_prefix = "10.0.0.112/28"

deploy_bastion         = true
deploy_vpn_gateway     = true
deploy_network_watcher = true
bastion_sku            = "Standard"
vpn_gateway_sku        = "VpnGw1AZ"

###############################################################################
# Spoke network (RFC 1918; agent subnet delegated to Microsoft.App/environments)
###############################################################################
spoke_vnet_address_space       = ["192.168.0.0/16"]
agent_subnet_prefix            = "192.168.0.0/24"
private_endpoint_subnet_prefix = "192.168.1.0/24"
jumpbox_subnet_prefix          = "192.168.2.0/24"

###############################################################################
# Peering
###############################################################################
# Set true to let the spoke use the hub VPN Gateway (requires deploy_vpn_gateway).
enable_gateway_transit = false

###############################################################################
# Optional
###############################################################################
# Point the spoke at the hub resolver instead of the linked zones:
# spoke_dns_servers = ["10.0.0.100"]   # = cidrhost(dns_inbound_subnet_prefix, 4)

# Azure OpenAI model deployments (availability/quota vary by region):
# openai_deployments = {
#   "gpt-4o" = { format = "OpenAI", name = "gpt-4o", version = "2024-11-20", sku_name = "GlobalStandard", sku_capacity = 30 }
# }

# Build agents / jump boxes (opt-in; needs an SSH key and an explicit SSH source CIDR):
# jumpbox_count                = 1
# jumpbox_admin_ssh_public_key = "ssh-rsa AAAA..."
# jumpbox_ssh_source_prefixes  = ["10.0.0.0/26"]   # hub Bastion subnet

# Governance (default no-op):
# role_assignments   = { "platform-owner" = { scope = "/subscriptions/00000000-0000-0000-0000-000000000000", role_definition_name = "Owner", principal_id = "<object-id>" } }
# defender_plans     = { VirtualMachines = "Standard", StorageAccounts = "Standard", KeyVaults = "Standard" }

tags = {
  Owner      = "platform-team"
  CostCenter = "12345"
}
