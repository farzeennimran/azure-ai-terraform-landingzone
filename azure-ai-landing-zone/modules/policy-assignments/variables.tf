variable "subscription_id" {
  description = "Full subscription resource ID (e.g. /subscriptions/xxxx) to scope assignments to."
  type        = string
}

variable "assignments" {
  description = "Subscription policy / initiative assignments keyed by name."
  type = map(object({
    policy_definition_id = string
    display_name         = optional(string)
    description          = optional(string)
    parameters           = optional(string)
    location             = optional(string)
    identity_type        = optional(string)
  }))
  default = {}
}
