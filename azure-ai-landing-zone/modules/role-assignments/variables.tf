variable "assignments" {
  description = "Role assignments keyed by an arbitrary name."
  type = map(object({
    scope                = string
    role_definition_name = string
    principal_id         = string
    principal_type       = optional(string)
  }))
  default = {}
}
