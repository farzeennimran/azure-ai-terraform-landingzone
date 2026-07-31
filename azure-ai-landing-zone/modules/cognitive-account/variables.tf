variable "name" {
  description = "Name of the Cognitive Services account."
  type        = string
}

variable "location" {
  description = "Azure region for the account."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the account in."
  type        = string
}

variable "kind" {
  description = "Kind of Cognitive Services account (e.g. OpenAI)."
  type        = string
}

variable "sku_name" {
  description = "SKU of the account."
  type        = string
  default     = "S0"
}

variable "custom_subdomain_name" {
  description = "Custom subdomain (required for private endpoints and Entra ID auth). Defaults to the account name when null."
  type        = string
  default     = null
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled."
  type        = bool
  default     = true
}

variable "deployments" {
  description = "Model deployments keyed by deployment name."
  type = map(object({
    format       = string
    name         = string
    version      = optional(string)
    sku_name     = optional(string, "GlobalStandard")
    sku_capacity = optional(number)
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to the account."
  type        = map(string)
  default     = {}
}
