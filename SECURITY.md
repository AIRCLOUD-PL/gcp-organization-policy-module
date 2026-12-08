# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **Least Privilege by Design**: The module only manages Organization Policy constraints — it never grants IAM roles, creates resources, or widens access on its own.
- **Guardrails, Not Just Audits**: Supports both enforcing (`allow_all`/`deny_all`/`enforce`) and audit-only (`dry_run_spec`-style) rule shapes so policies can be rolled out safely.
- **Explicit Inheritance Control**: `inherit_from_parent` and `reset` are first-class inputs, so policy inheritance across the resource hierarchy (organization → folder → project) is always deliberate, never accidental.
- **Compliance**: Supports enforcing CIS, NIST and other benchmark-derived constraints (e.g. disabling service account key creation, restricting serial port access) across an organization, folder, or project.

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
