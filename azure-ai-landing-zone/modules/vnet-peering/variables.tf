variable "name" {
  description = "Name of the peering."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the local virtual network."
  type        = string
}

variable "virtual_network_name" {
  description = "Name of the local virtual network the peering is created on."
  type        = string
}

variable "remote_virtual_network_id" {
  description = "Resource ID of the remote virtual network to peer with."
  type        = string
}

variable "allow_virtual_network_access" {
  description = "Allow VMs in the remote VNet to access VMs in the local VNet."
  type        = bool
  default     = true
}

variable "allow_forwarded_traffic" {
  description = "Allow forwarded (transitive) traffic from the remote VNet."
  type        = bool
  default     = true
}

variable "allow_gateway_transit" {
  description = "Allow the remote VNet to use this VNet's gateway (set on the hub side)."
  type        = bool
  default     = false
}

variable "use_remote_gateways" {
  description = "Use the remote VNet's gateway (set on the spoke side; requires gateway transit on the hub peering)."
  type        = bool
  default     = false
}
