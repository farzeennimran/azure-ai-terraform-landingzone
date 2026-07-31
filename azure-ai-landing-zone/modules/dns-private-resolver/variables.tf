variable "name_prefix" {
  description = "Prefix used to name the resolver and its endpoints."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the resolver in."
  type        = string
}

variable "virtual_network_id" {
  description = "Resource ID of the VNet the resolver is bound to (the hub VNet)."
  type        = string
}

variable "inbound_subnet_id" {
  description = "Resource ID of the delegated inbound endpoint subnet."
  type        = string
}

variable "inbound_subnet_prefix" {
  description = "CIDR of the inbound endpoint subnet, used to derive a static resolver IP."
  type        = string
}

variable "inbound_endpoint_ip" {
  description = "Static IP for the inbound endpoint. Null derives the 5th address of the inbound subnet."
  type        = string
  default     = null
}

variable "outbound_subnet_id" {
  description = "Resource ID of the delegated outbound endpoint subnet."
  type        = string
}

variable "linked_vnet_ids" {
  description = "VNet IDs to link to the forwarding ruleset (hub and any spokes)."
  type        = list(string)
  default     = []
}

variable "forwarding_rules" {
  description = "Conditional DNS forwarding rules keyed by name."
  type = map(object({
    domain  = string
    enabled = optional(bool, true)
    target_dns_servers = list(object({
      ip_address = string
      port       = optional(number, 53)
    }))
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to the resolver resources."
  type        = map(string)
  default     = {}
}
