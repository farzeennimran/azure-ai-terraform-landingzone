output "enabled_plans" {
  description = "Resource types with a Defender plan configured."
  value       = keys(var.plans)
}
