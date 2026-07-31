variable "name_prefix" {
  description = "Prefix used to name the VNet links."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the zones in."
  type        = string
}

variable "zones" {
  description = "Private DNS zones to create, keyed by short name (value is the zone FQDN)."
  type        = map(string)
}

variable "linked_vnet_ids" {
  description = "VNet IDs to link each zone to."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to the zones."
  type        = map(string)
  default     = {}
}
