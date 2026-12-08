<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# gcp-organization-policy-module

**GCP Organization Policy Terraform module — parameterised, google 6.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/gcp-organization-policy-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/gcp-organization-policy-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/gcp-organization-policy-module?sort=semver)](https://github.com/AIRCLOUD-PL/gcp-organization-policy-module/releases)

This Terraform module manages GCP Organization Policy (Org Policy v2) constraints at organization, folder, or project scope, via the modern `google_org_policy_policy` resource.

## Features

- **Org Policy v2 only**: uses `google_org_policy_policy`, not the legacy, deprecated `google_organization_policy` resource.
- **Any scope**: targets an organization, a folder, or a project through a single `parent` input.
- **Multiple constraints at once**: a `policies` map manages any number of constraints in one module call.
- **Full rule surface**: boolean enforcement (`enforce`), list allow/deny (`allow_all`, `deny_all`, `allowed_values`, `denied_values`), conditional rules (`condition_expression`), and explicit inheritance control (`inherit_from_parent`, `reset`).

## Usage

Pin the module to a release tag:

```hcl
module "org_policy" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-organization-policy-module.git?ref=v1.0.0"

  # required inputs
  parent   = "..."
  policies = {}
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

```hcl
module "org_policy" {
  source = "git::https://github.com/AIRCLOUD-PL/gcp-organization-policy-module.git?ref=v1.0.0"

  parent = "organizations/123456789012"

  policies = {
    "iam.disableServiceAccountKeyCreation" = {
      rules = [
        {
          enforce = true
        }
      ]
    }

    "gcp.resourceLocations" = {
      rules = [
        {
          allowed_values = ["in:europe-locations"]
        }
      ]
    }
  }
}
```

## Security Features

- **No standing access**: the module only writes Organization Policy constraints — it never grants IAM roles, creates resources, or manages credentials.
- **Explicit inheritance**: `inherit_from_parent` and `reset` are first-class inputs on every constraint, so policy inheritance across the resource hierarchy is always a deliberate choice.
- **Conditional guardrails**: `condition_expression` lets a rule apply only to matching resources (e.g. non-production environments), supporting staged rollouts instead of blanket enforcement.
- **CIS/NIST-aligned constraints**: designed around common benchmark constraints such as `iam.disableServiceAccountKeyCreation` and `compute.disableSerialPortAccess`.

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic Org Policy](./examples/basic-org-policy/) — a single enforcing boolean constraint at an organization.
- [Complete Org Policy](./examples/complete-org-policy/) — list constraint with allow/deny values, an explicit inherit/reset constraint, and a conditional rule.

## Contributing

Please read our [contributing guidelines](CONTRIBUTING.md) before submitting pull requests.

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | 6.50.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_org_policy_policy.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/org_policy_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_parent"></a> [parent](#input\_parent) | Full resource ID the policies apply to: "organizations/{organization\_id}", "folders/{folder\_id}", or "projects/{project\_id}". | `string` | n/a | yes |
| <a name="input_policies"></a> [policies](#input\_policies) | Map of Organization Policy (Org Policy v2) constraints to manage, keyed by the<br/>bare constraint name (e.g. "iam.disableServiceAccountKeyCreation",<br/>"compute.disableSerialPortAccess" — without a "constraints/" prefix).<br/><br/>Each entry supports:<br/>  - inherit\_from\_parent: whether policy rules set higher up the resource<br/>    hierarchy are inherited into the effective policy. Only valid for<br/>    list constraints.<br/>  - reset: ignore policies set above this resource and restore the<br/>    constraint's default enforcement behaviour. If set, rules must be<br/>    empty and inherit\_from\_parent must be false.<br/>  - rules: ordered list of policy rules. Each rule supports:<br/>      - enforce: for boolean constraints, whether the constraint is enforced.<br/>      - allow\_all / deny\_all: for list constraints, allow or deny every value.<br/>      - allowed\_values / denied\_values: for list constraints, explicit allow/deny lists.<br/>      - condition\_expression: CEL expression that scopes this rule to matching resources. | <pre>map(object({<br/>    inherit_from_parent = optional(bool)<br/>    reset               = optional(bool)<br/>    rules = optional(list(object({<br/>      enforce              = optional(bool)<br/>      allow_all            = optional(bool)<br/>      deny_all             = optional(bool)<br/>      allowed_values       = optional(list(string))<br/>      denied_values        = optional(list(string))<br/>      condition_expression = optional(string)<br/>    })), [])<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | Map of constraint name to the google\_org\_policy\_policy resource ID. |
| <a name="output_policy_names"></a> [policy\_names](#output\_policy\_names) | Map of constraint name to the full Organization Policy resource name. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with GCP landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
