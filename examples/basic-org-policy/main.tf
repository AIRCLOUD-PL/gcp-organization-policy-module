# Basic Org Policy Example
# This example demonstrates how to enforce a single boolean-style constraint
# (disabling service account key creation) at an organization.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "example-project"
}

module "org_policy" {
  source = "../../"

  parent = "organizations/123456789012"

  policies = {
    "iam.disableServiceAccountKeyCreation" = {
      rules = [
        {
          enforce = true
        }
      ]
    }
  }
}

# Outputs
output "policy_ids" {
  description = "Map of constraint name to policy resource ID"
  value       = module.org_policy.policy_ids
}

output "policy_names" {
  description = "Map of constraint name to full policy resource name"
  value       = module.org_policy.policy_names
}
