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
  description = "Address space for the spoke VNet."
  type        = list(string)
}

variable "agent_subnet_prefix" {
  description = "CIDR for the Foundry Agent Service subnet (delegated to Microsoft.App/environments)."
  type        = string
}

variable "private_endpoint_subnet_prefix" {
  description = "CIDR for the private endpoint subnet."
  type        = string
}

variable "jumpbox_subnet_prefix" {
  description = "CIDR for the jump box subnet."
  type        = string
}

variable "dns_servers" {
  description = "Custom DNS servers for the VNet. Empty uses Azure-provided DNS."
  type        = list(string)
  default     = []
}

variable "jumpbox_ssh_source_prefixes" {
  description = "Explicit source CIDR ranges allowed to SSH into the jump box subnet (e.g. the hub Bastion subnet). Empty creates no SSH rule. Service tags like \"VirtualNetwork\" are rejected by some org policies."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to all resources in the module."
  type        = map(string)
  default     = {}
}
