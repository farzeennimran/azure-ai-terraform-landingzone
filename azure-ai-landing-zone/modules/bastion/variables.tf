variable "name" {
  description = "Name of the Bastion host."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the Bastion host in."
  type        = string
}

variable "subnet_id" {
  description = "Resource ID of AzureBastionSubnet."
  type        = string
}

variable "sku" {
  description = "Bastion SKU (Basic, Standard, Premium)."
  type        = string
  default     = "Standard"
}

variable "tags" {
  description = "Tags applied to the Bastion host and public IP."
  type        = map(string)
  default     = {}
}
