resource "azurerm_virtual_network" "spoke" {
  name                = "${var.name_prefix}-spoke-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  dns_servers         = var.dns_servers

  tags = var.tags
}

########################################
# Subnets
########################################

# Delegated to Azure Container Apps environments, as required by the Foundry
# Agent Service for VNet injection (minimum /27, /24 recommended).
resource "azurerm_subnet" "agent" {
  name                 = "${var.name_prefix}-agent-snet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.agent_subnet_prefix]

  delegation {
    name = "aca-environments"
    service_delegation {
      name    = "Microsoft.App/environments"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "private_endpoint" {
  name                              = "${var.name_prefix}-pe-snet"
  resource_group_name               = var.resource_group_name
  virtual_network_name              = azurerm_virtual_network.spoke.name
  address_prefixes                  = [var.private_endpoint_subnet_prefix]
  private_endpoint_network_policies = "Disabled"
}

resource "azurerm_subnet" "jumpbox" {
  name                 = "${var.name_prefix}-jumpbox-snet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = [var.jumpbox_subnet_prefix]
}

########################################
# Network security groups
########################################

# No custom rules: the default AllowVnetInBound rule permits intra-VNet traffic
# to the private endpoints, and default rules deny inbound from the Internet.
# Adding explicit allow rules with broad (service-tag) sources is rejected by
# some organization policies, so they are intentionally omitted here.
resource "azurerm_network_security_group" "private_endpoint" {
  name                = "${var.name_prefix}-pe-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# The SSH allow rule is created only when explicit source CIDRs are supplied
# (e.g. the hub Bastion subnet). Service tags such as "VirtualNetwork" and
# wildcards are rejected by policies that require limited source addresses.
resource "azurerm_network_security_group" "jumpbox" {
  name                = "${var.name_prefix}-jumpbox-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  dynamic "security_rule" {
    for_each = length(var.jumpbox_ssh_source_prefixes) > 0 ? [1] : []
    content {
      name                       = "AllowSshInbound"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefixes    = var.jumpbox_ssh_source_prefixes
      destination_address_prefix = "*"
    }
  }

  tags = var.tags
}

resource "azurerm_subnet_network_security_group_association" "private_endpoint" {
  subnet_id                 = azurerm_subnet.private_endpoint.id
  network_security_group_id = azurerm_network_security_group.private_endpoint.id
}

resource "azurerm_subnet_network_security_group_association" "jumpbox" {
  subnet_id                 = azurerm_subnet.jumpbox.id
  network_security_group_id = azurerm_network_security_group.jumpbox.id
}

