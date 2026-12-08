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

- **Explicit Subnet Topology**: Public and private subnets are declared explicitly by the caller — nothing is inferred or defaulted into existence
- **No Implicit Public Egress for Private Subnets**: Private subnets only get a default route when `enable_nat_gateway = true`; with it disabled they have no outbound route at all
- **Least Surface Area**: v1.0.0 creates only the resources needed for routing (VPC, subnets, Internet Gateway, NAT Gateway, route tables) — no security groups, NACLs, or flow logs are created or modified
- **Deterministic NAT Placement**: The shared NAT Gateway is always placed in the same (sorted) public subnet, so its placement is reproducible across plans

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
