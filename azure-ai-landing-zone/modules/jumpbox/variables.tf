variable "name" {
  description = "Name of the jump box VM (also used for its NIC)."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the VM in."
  type        = string
}

variable "subnet_id" {
  description = "Subnet to attach the VM NIC to."
  type        = string
}

variable "vm_size" {
  description = "VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Admin username."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for the admin user."
  type        = string

  validation {
    condition     = length(trimspace(var.admin_ssh_public_key)) > 0
    error_message = "admin_ssh_public_key must be set when a jump box is created (jumpbox_count > 0)."
  }
}

variable "tags" {
  description = "Tags applied to the VM and NIC."
  type        = map(string)
  default     = {}
}
