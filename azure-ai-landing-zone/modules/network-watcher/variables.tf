variable "name" {
  description = "Name of the Network Watcher."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the Network Watcher in."
  type        = string
}

variable "tags" {
  description = "Tags applied to the Network Watcher."
  type        = map(string)
  default     = {}
}
