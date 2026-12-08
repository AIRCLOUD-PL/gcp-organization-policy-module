# Complete Org Policy Example
# This example exercises the full schema surface of the module: a list
# constraint with allowed/denied values, a constraint with explicit
# inherit_from_parent/reset, and a constraint with a conditional rule.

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
    # List constraint mixing explicit allowed and denied values.
    "gcp.resourceLocations" = {
      rules = [
        {
          allowed_values = ["in:europe-locations"]
          denied_values  = ["in:asia-locations"]
        }
      ]
    }

    # Constraint that resets to the constraint's default enforcement and
    # does not inherit anything set higher up the resource hierarchy.
    "iam.disableServiceAccountKeyUpload" = {
      inherit_from_parent = false
      reset               = true
    }

    # Constraint with a conditional rule scoped by a CEL expression, plus an
    # unconditional fallback rule.
    "compute.disableSerialPortAccess" = {
      rules = [
        {
          enforce              = false
          condition_expression = "resource.matchTag('123456789012/environment', 'non-prod')"
        },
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
