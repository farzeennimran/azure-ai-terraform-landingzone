###############################################################################
# HUB
# Hub virtual network + Bastion, VPN Gateway, DNS Private Resolver, Private DNS
# zones, Network Watcher, and governance (role/policy assignments, Defender).
###############################################################################

data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "hub" {
  name     = local.hub_resource_group_name
  location = var.location
  tags     = local.common_tags
}

# -----------------------------------------------------------------------------
# Hub virtual network: AzureBastionSubnet, GatewaySubnet, and delegated DNS
# resolver inbound / outbound subnets.
# -----------------------------------------------------------------------------
module "hub_networking" {
  source = "./modules/hub-networking"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name

  vnet_address_space         = var.hub_vnet_address_space
  bastion_subnet_prefix      = var.bastion_subnet_prefix
  gateway_subnet_prefix      = var.gateway_subnet_prefix
  dns_inbound_subnet_prefix  = var.dns_inbound_subnet_prefix
  dns_outbound_subnet_prefix = var.dns_outbound_subnet_prefix

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Azure Bastion
# -----------------------------------------------------------------------------
module "bastion" {
  source = "./modules/bastion"
  count  = var.deploy_bastion ? 1 : 0

  name                = "${local.name_prefix}-bastion"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  subnet_id           = module.hub_networking.bastion_subnet_id
  sku                 = var.bastion_sku

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# VPN Gateway (AZ SKU + zone-redundant public IP)
# -----------------------------------------------------------------------------
module "vpn_gateway" {
  source = "./modules/vpn-gateway"
  count  = var.deploy_vpn_gateway ? 1 : 0

  name                = "${local.name_prefix}-vpngw"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name
  subnet_id           = module.hub_networking.gateway_subnet_id
  sku                 = var.vpn_gateway_sku
  pip_zones           = var.vpn_gateway_pip_zones

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Azure DNS Private Resolver (+ forwarding ruleset linked to hub and spoke)
# -----------------------------------------------------------------------------
module "dns_private_resolver" {
  source = "./modules/dns-private-resolver"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name

  virtual_network_id    = module.hub_networking.vnet_id
  inbound_subnet_id     = module.hub_networking.dns_inbound_subnet_id
  inbound_subnet_prefix = var.dns_inbound_subnet_prefix
  outbound_subnet_id    = module.hub_networking.dns_outbound_subnet_id
  forwarding_rules      = var.dns_forwarding_rules
  linked_vnet_ids       = local.linked_vnet_ids

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Private DNS zones for Private Link (linked to hub and spoke)
# -----------------------------------------------------------------------------
module "private_dns_zones" {
  source = "./modules/private-dns-zones"

  name_prefix         = local.name_prefix
  resource_group_name = azurerm_resource_group.hub.name

  zones           = var.private_dns_zones
  linked_vnet_ids = local.linked_vnet_ids

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Network Watcher
# -----------------------------------------------------------------------------
module "network_watcher" {
  source = "./modules/network-watcher"
  count  = var.deploy_network_watcher ? 1 : 0

  name                = "${local.name_prefix}-nw"
  location            = azurerm_resource_group.hub.location
  resource_group_name = azurerm_resource_group.hub.name

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Governance: role assignments
# -----------------------------------------------------------------------------
module "role_assignments" {
  source = "./modules/role-assignments"

  assignments = var.role_assignments
}

# -----------------------------------------------------------------------------
# Governance: subscription policy assignments
# -----------------------------------------------------------------------------
module "policy_assignments" {
  source = "./modules/policy-assignments"

  subscription_id = data.azurerm_subscription.current.id
  assignments     = var.policy_assignments
}

# -----------------------------------------------------------------------------
# Microsoft Defender for Cloud (subscription-scoped)
# -----------------------------------------------------------------------------
module "defender" {
  source = "./modules/defender"

  plans            = var.defender_plans
  security_contact = var.defender_security_contact
}

# -----------------------------------------------------------------------------
# Peering: hub -> spoke
# -----------------------------------------------------------------------------
module "hub_to_spoke_peering" {
  source = "./modules/vnet-peering"

  name                      = "${local.name_prefix}-hub-to-spoke"
  resource_group_name       = azurerm_resource_group.hub.name
  virtual_network_name      = module.hub_networking.vnet_name
  remote_virtual_network_id = module.spoke_networking.vnet_id

  allow_gateway_transit = var.enable_gateway_transit
  use_remote_gateways   = false
}
