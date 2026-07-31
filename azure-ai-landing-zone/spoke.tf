###############################################################################
# SPOKE
# Spoke virtual network + Azure OpenAI and Azure AI Foundry (hub + project),
# reached over private endpoints, plus optional build agents / jump boxes.
###############################################################################

resource "azurerm_resource_group" "spoke" {
  name     = local.spoke_resource_group_name
  location = var.location
  tags     = local.common_tags
}

# -----------------------------------------------------------------------------
# Spoke virtual network: agent (delegated), private endpoint, and jump box
# subnets, plus NSGs.
# -----------------------------------------------------------------------------
module "spoke_networking" {
  source = "./modules/spoke-networking"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name

  vnet_address_space             = var.spoke_vnet_address_space
  agent_subnet_prefix            = var.agent_subnet_prefix
  private_endpoint_subnet_prefix = var.private_endpoint_subnet_prefix
  jumpbox_subnet_prefix          = var.jumpbox_subnet_prefix
  dns_servers                    = var.spoke_dns_servers
  jumpbox_ssh_source_prefixes    = var.jumpbox_ssh_source_prefixes

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Azure OpenAI (private; public network access disabled)
# -----------------------------------------------------------------------------
module "openai" {
  source = "./modules/cognitive-account"

  name                = "${local.name_prefix}-openai"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name

  kind                          = "OpenAI"
  sku_name                      = var.openai_sku_name
  public_network_access_enabled = false
  deployments                   = var.openai_deployments

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Azure AI Foundry hub + project (+ backing storage and key vault, all private)
# -----------------------------------------------------------------------------
module "ai_foundry" {
  source = "./modules/ai-foundry"

  name                = "${local.name_prefix}-hub"
  project_name        = "${local.name_prefix}-proj"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name

  public_network_access                 = "Disabled"
  storage_public_network_access_enabled = false
  key_vault_public_network_access       = false

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Private endpoints for OpenAI, the Foundry hub, and its storage / key vault.
# DNS zone groups are bound to the hub's private DNS zones automatically.
# -----------------------------------------------------------------------------
module "private_endpoint" {
  source   = "./modules/private-endpoint"
  for_each = local.private_endpoints

  name                = "${local.name_prefix}-${each.key}-pe"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  subnet_id           = module.spoke_networking.private_endpoint_subnet_id

  private_connection_resource_id = each.value.resource_id
  subresource_names              = each.value.subresource_names
  private_dns_zone_ids           = compact([for k in each.value.dns_zone_keys : lookup(module.private_dns_zones.zone_ids, k, "")])

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Build agents / jump boxes (opt-in via jumpbox_count)
# -----------------------------------------------------------------------------
module "jumpbox" {
  source = "./modules/jumpbox"
  count  = var.jumpbox_count

  name                = "${local.name_prefix}-jump-${count.index + 1}"
  location            = azurerm_resource_group.spoke.location
  resource_group_name = azurerm_resource_group.spoke.name
  subnet_id           = module.spoke_networking.jumpbox_subnet_id

  vm_size              = var.jumpbox_vm_size
  admin_username       = var.jumpbox_admin_username
  admin_ssh_public_key = var.jumpbox_admin_ssh_public_key

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Peering: spoke -> hub (waits for the VPN Gateway when gateway transit is used)
# -----------------------------------------------------------------------------
module "spoke_to_hub_peering" {
  source = "./modules/vnet-peering"

  name                      = "${local.name_prefix}-spoke-to-hub"
  resource_group_name       = azurerm_resource_group.spoke.name
  virtual_network_name      = module.spoke_networking.vnet_name
  remote_virtual_network_id = module.hub_networking.vnet_id

  allow_gateway_transit = false
  use_remote_gateways   = var.enable_gateway_transit

  depends_on = [module.vpn_gateway]
}
