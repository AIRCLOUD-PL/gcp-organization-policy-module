# GCP Organization Policy Module
# Manages GCP Organization Policy (Org Policy v2) constraints at organization,
# folder, or project scope via the modern google_org_policy_policy resource.
#
# Intentionally does NOT use the legacy, deprecated google_organization_policy
# (pre-Org-Policy-v2) resource.

resource "google_org_policy_policy" "this" {
  for_each = var.policies

  # The policy resource name embeds the bare constraint name (no "constraints/"
  # prefix) — confirmed against the google provider's resource schema, e.g.
  # "organizations/123456789/policies/iam.disableServiceAccountKeyCreation".
  name   = "${var.parent}/policies/${each.key}"
  parent = var.parent

  spec {
    inherit_from_parent = each.value.inherit_from_parent
    reset               = each.value.reset

    dynamic "rules" {
      for_each = each.value.rules
      content {
        # The underlying API represents these boolean-style fields as the
        # quoted strings "TRUE"/"FALSE", not native HCL booleans.
        enforce   = rules.value.enforce == null ? null : (rules.value.enforce ? "TRUE" : "FALSE")
        allow_all = rules.value.allow_all == null ? null : (rules.value.allow_all ? "TRUE" : "FALSE")
        deny_all  = rules.value.deny_all == null ? null : (rules.value.deny_all ? "TRUE" : "FALSE")

        dynamic "values" {
          for_each = (rules.value.allowed_values != null || rules.value.denied_values != null) ? [1] : []
          content {
            allowed_values = rules.value.allowed_values
            denied_values  = rules.value.denied_values
          }
        }

        dynamic "condition" {
          for_each = rules.value.condition_expression != null ? [1] : []
          content {
            expression = rules.value.condition_expression
          }
        }
      }
    }
  }
}
