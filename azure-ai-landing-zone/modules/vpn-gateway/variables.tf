variable "name" {
  description = "Name of the VPN Gateway."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the gateway in."
  type        = string
}

variable "subnet_id" {
  description = "Resource ID of GatewaySubnet."
  type        = string
}

variable "sku" {
  description = "VPN Gateway SKU. Only AZ SKUs (VpnGw1AZ-VpnGw5AZ) are accepted by Azure for new gateways."
  type        = string
  default     = "VpnGw1AZ"
}

variable "pip_zones" {
  description = "Availability zones for the gateway public IP. [\"1\",\"2\",\"3\"] = zone-redundant (required by AZ SKUs); empty for regions without zones."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "vpn_type" {
  description = "VPN type (RouteBased or PolicyBased)."
  type        = string
  default     = "RouteBased"
}

variable "tags" {
  description = "Tags applied to the gateway and public IP."
  type        = map(string)
  default     = {}
}
