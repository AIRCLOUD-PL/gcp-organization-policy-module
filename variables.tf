variable "parent" {
  description = "Full resource ID the policies apply to: \"organizations/{organization_id}\", \"folders/{folder_id}\", or \"projects/{project_id}\"."
  type        = string

  validation {
    condition = (
      can(regex("^organizations/[^/]+$", var.parent)) ||
      can(regex("^folders/[^/]+$", var.parent)) ||
      can(regex("^projects/[^/]+$", var.parent))
    )
    error_message = "parent must be one of \"organizations/{id}\", \"folders/{id}\", or \"projects/{id}\"."
  }
}

variable "policies" {
  description = <<-EOT
    Map of Organization Policy (Org Policy v2) constraints to manage, keyed by the
    bare constraint name (e.g. "iam.disableServiceAccountKeyCreation",
    "compute.disableSerialPortAccess" — without a "constraints/" prefix).

    Each entry supports:
      - inherit_from_parent: whether policy rules set higher up the resource
        hierarchy are inherited into the effective policy. Only valid for
        list constraints.
      - reset: ignore policies set above this resource and restore the
        constraint's default enforcement behaviour. If set, rules must be
        empty and inherit_from_parent must be false.
      - rules: ordered list of policy rules. Each rule supports:
          - enforce: for boolean constraints, whether the constraint is enforced.
          - allow_all / deny_all: for list constraints, allow or deny every value.
          - allowed_values / denied_values: for list constraints, explicit allow/deny lists.
          - condition_expression: CEL expression that scopes this rule to matching resources.
  EOT
  type = map(object({
    inherit_from_parent = optional(bool)
    reset               = optional(bool)
    rules = optional(list(object({
      enforce              = optional(bool)
      allow_all            = optional(bool)
      deny_all             = optional(bool)
      allowed_values       = optional(list(string))
      denied_values        = optional(list(string))
      condition_expression = optional(string)
    })), [])
  }))
}
