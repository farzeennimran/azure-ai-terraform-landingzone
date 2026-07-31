locals {
  # 5th address of the inbound subnet (offset 4 skips Azure's reserved .0-.3).
  inbound_ip = coalesce(var.inbound_endpoint_ip, cidrhost(var.inbound_subnet_prefix, 4))
}

resource "azurerm_private_dns_resolver" "this" {
  name                = "${var.name_prefix}-dnspr"
  location            = var.location
  resource_group_name = var.resource_group_name
  virtual_network_id  = var.virtual_network_id

  tags = var.tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "this" {
  name                    = "${var.name_prefix}-dnspr-in"
  location                = var.location
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id

  ip_configurations {
    private_ip_allocation_method = "Static"
    subnet_id                    = var.inbound_subnet_id
    private_ip_address           = local.inbound_ip
  }

  tags = var.tags
}

resource "azurerm_private_dns_resolver_outbound_endpoint" "this" {
  name                    = "${var.name_prefix}-dnspr-out"
  location                = var.location
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  subnet_id               = var.outbound_subnet_id

  tags = var.tags
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "this" {
  name                                       = "${var.name_prefix}-dnspr-ruleset"
  location                                   = var.location
  resource_group_name                        = var.resource_group_name
  private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.this.id]

  tags = var.tags
}

resource "azurerm_private_dns_resolver_virtual_network_link" "this" {
  for_each = { for idx, id in var.linked_vnet_ids : idx => id }

  name                      = "link-${each.key}"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
  virtual_network_id        = each.value
}

resource "azurerm_private_dns_resolver_forwarding_rule" "this" {
  for_each = var.forwarding_rules

  name                      = each.key
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
  domain_name               = each.value.domain
  enabled                   = each.value.enabled

  dynamic "target_dns_servers" {
    for_each = each.value.target_dns_servers
    content {
      ip_address = target_dns_servers.value.ip_address
      port       = target_dns_servers.value.port
    }
  }
}
