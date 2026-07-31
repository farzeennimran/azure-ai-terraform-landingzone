variable "name_prefix" {
  description = "Prefix used to name the VNet and subnets."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the network in."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the hub VNet."
  type        = list(string)
}

variable "bastion_subnet_prefix" {
  description = "CIDR for AzureBastionSubnet."
  type        = string
}

variable "gateway_subnet_prefix" {
  description = "CIDR for GatewaySubnet."
  type        = string
}

variable "dns_inbound_subnet_prefix" {
  description = "CIDR for the DNS resolver inbound subnet."
  type        = string
}

variable "dns_outbound_subnet_prefix" {
  description = "CIDR for the DNS resolver outbound subnet."
  type        = string
}

variable "tags" {
  description = "Tags applied to the VNet."
  type        = map(string)
  default     = {}
}
