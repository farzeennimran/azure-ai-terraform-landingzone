output "assignment_ids" {
  description = "Map of policy assignment IDs keyed by name."
  value       = { for k, pa in azurerm_subscription_policy_assignment.this : k => pa.id }
}
