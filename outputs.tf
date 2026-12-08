output "policy_ids" {
  description = "Map of constraint name to the google_org_policy_policy resource ID."
  value       = { for k, v in google_org_policy_policy.this : k => v.id }
}

output "policy_names" {
  description = "Map of constraint name to the full Organization Policy resource name."
  value       = { for k, v in google_org_policy_policy.this : k => v.name }
}
