variable "plans" {
  description = "Defender for Cloud plans keyed by resource type, with tier Free or Standard."
  type        = map(string)
  default     = {}
}

variable "security_contact" {
  description = "Optional security contact."
  type = object({
    email               = string
    phone               = optional(string)
    alert_notifications = optional(bool, true)
    alerts_to_admins    = optional(bool, true)
  })
  default = null
}
