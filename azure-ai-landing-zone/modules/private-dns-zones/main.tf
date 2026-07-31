resource "azurerm_private_dns_zone" "this" {
  for_each = var.zones

  name                = each.value
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# Link every zone to every supplied VNet. Keys combine the zone short name and
# the VNet index so each link is uniquely addressable.
resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = {
    for pair in setproduct(keys(var.zones), range(length(var.linked_vnet_ids))) :
    "${pair[0]}-${pair[1]}" => {
      zone_key = pair[0]
      vnet_id  = var.linked_vnet_ids[pair[1]]
    }
  }

  name                  = "${var.name_prefix}-${each.key}-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this[each.value.zone_key].name
  virtual_network_id    = each.value.vnet_id
  registration_enabled  = false

  tags = var.tags
}
