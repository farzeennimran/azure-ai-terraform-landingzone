variable "name" {
  description = "Name of the private endpoint."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the private endpoint in."
  type        = string
}

variable "subnet_id" {
  description = "Subnet to place the private endpoint in."
  type        = string
}

variable "private_connection_resource_id" {
  description = "Resource ID of the service the private endpoint connects to."
  type        = string
}

variable "subresource_names" {
  description = "Sub-resource (group ID) the private endpoint targets, e.g. [\"blob\"], [\"vault\"], [\"account\"], [\"amlworkspace\"]."
  type        = list(string)
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs to bind to the endpoint. Empty creates no private_dns_zone_group."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to the private endpoint."
  type        = map(string)
  default     = {}
}
