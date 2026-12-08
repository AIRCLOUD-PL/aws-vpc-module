<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# aws-vpc-module

**AWS VPC Terraform module — parameterised, aws 6.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/aws-vpc-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/aws-vpc-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/aws-vpc-module?sort=semver)](https://github.com/AIRCLOUD-PL/aws-vpc-module/releases)

This Terraform module creates an AWS VPC with public and private subnets, an Internet Gateway, route tables and associations, and an optional single shared NAT Gateway for private subnet egress.

## Features

- **Public & Private Subnets**: Declare any number of public and private subnets as simple keyed maps (`cidr_block` + `availability_zone` per subnet)
- **Internet Gateway & Routing**: Public subnets get a default route to an Internet Gateway; private subnets get a default route to the NAT Gateway (when enabled)
- **Optional Shared NAT Gateway**: One NAT Gateway, placed deterministically in the first (sorted) public subnet, shared by every private subnet
- **No Hidden Defaults**: Subnet CIDRs and AZs are entirely caller-supplied — nothing is auto-generated or inferred

## Usage

Pin the module to a release tag:

```hcl
module "vpc" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-vpc-module.git?ref=v1.0.0"

  vpc_name       = "my-vpc"
  vpc_cidr_block = "10.0.0.0/16"

  public_subnets = {
    public-a = {
      cidr_block        = "10.0.0.0/24"
      availability_zone = "eu-west-1a"
    }
  }

  private_subnets = {
    private-a = {
      cidr_block        = "10.0.1.0/24"
      availability_zone = "eu-west-1a"
    }
  }
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

## Security Features

- **Explicit Topology Only**: Every subnet's CIDR and AZ is caller-supplied — the module never widens or auto-expands a CIDR block
- **No Implicit Public Egress for Private Subnets**: Private subnets get a default route only when `enable_nat_gateway = true`; with it disabled they have no outbound route at all
- **Least Surface Area**: v1.0.0 creates only VPC, subnets, Internet Gateway, NAT Gateway and route tables — no security groups, NACLs, VPC endpoints or flow logs are created or modified
- **Deterministic NAT Placement**: The shared NAT Gateway always lands in the same (sorted) public subnet, so its placement is reproducible across plans and reviews

### Design tradeoff: one shared NAT Gateway, not one per AZ

v1.0.0 deliberately creates **at most one NAT Gateway**, placed in the first public subnet (by sorted logical name), and routes every private subnet through it — instead of one NAT Gateway per Availability Zone. This keeps the module simple and avoids AWS's per-NAT-Gateway hourly + data-processing charges multiplying by AZ count. The tradeoff: all private-subnet egress depends on the single AZ that hosts the NAT Gateway, so an AZ outage there affects private-subnet egress everywhere else too. For workloads that need per-AZ NAT redundancy, don't use this module as-is for that tier, or wait for a future major version that adds a `one_nat_gateway_per_az` option.

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic VPC](./examples/basic-vpc/): single AZ, one public subnet, one private subnet, NAT enabled
- [Complete VPC](./examples/complete-vpc/): 3 Availability Zones, 3 public + 3 private subnets, NAT enabled, explicit tags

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
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_eip.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_internet_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_nat_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.private_nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.public_internet](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_subnet.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_enable_dns_hostnames"></a> [enable\_dns\_hostnames](#input\_enable\_dns\_hostnames) | Whether instances with a public IP get a corresponding public DNS hostname. | `bool` | `true` | no |
| <a name="input_enable_dns_support"></a> [enable\_dns\_support](#input\_enable\_dns\_support) | Whether DNS resolution is supported for the VPC. | `bool` | `true` | no |
| <a name="input_enable_nat_gateway"></a> [enable\_nat\_gateway](#input\_enable\_nat\_gateway) | Whether to create a NAT Gateway for private subnet egress.<br/><br/>v1.0.0 creates exactly one shared NAT Gateway, placed in the first public subnet<br/>(by sorted logical name), and routes every private subnet through it. This is a<br/>deliberate cost/simplicity tradeoff for v1.0.0: one NAT Gateway rather than one per<br/>Availability Zone. It is cheaper to run but means private-subnet egress in every AZ<br/>depends on the AZ that hosts the single NAT Gateway. See the README for details. | `bool` | `true` | no |
| <a name="input_private_subnets"></a> [private\_subnets](#input\_private\_subnets) | Map of private subnets to create, keyed by a logical subnet name.<br/><br/>Each object supports:<br/>- `cidr_block`        (required) IPv4 CIDR block for the subnet.<br/>- `availability_zone` (required) Availability zone the subnet is created in.<br/><br/>Private subnets are associated with the private route table (default route via<br/>the shared NAT Gateway, when `enable_nat_gateway` is true). | <pre>map(object({<br/>    cidr_block        = string<br/>    availability_zone = string<br/>  }))</pre> | n/a | yes |
| <a name="input_public_subnets"></a> [public\_subnets](#input\_public\_subnets) | Map of public subnets to create, keyed by a logical subnet name.<br/><br/>Each object supports:<br/>- `cidr_block`        (required) IPv4 CIDR block for the subnet.<br/>- `availability_zone` (required) Availability zone the subnet is created in.<br/><br/>Public subnets get `map_public_ip_on_launch = true` and are associated with the<br/>public route table (default route via the Internet Gateway). | <pre>map(object({<br/>    cidr_block        = string<br/>    availability_zone = string<br/>  }))</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to all resources created by this module. | `map(string)` | `{}` | no |
| <a name="input_vpc_cidr_block"></a> [vpc\_cidr\_block](#input\_vpc\_cidr\_block) | IPv4 CIDR block for the VPC (e.g. "10.0.0.0/16"). | `string` | n/a | yes |
| <a name="input_vpc_name"></a> [vpc\_name](#input\_vpc\_name) | Name of the VPC. Used as the Name tag on the VPC and as a prefix for related resources. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_nat_gateway_id"></a> [nat\_gateway\_id](#output\_nat\_gateway\_id) | ID of the shared NAT Gateway, or null when enable\_nat\_gateway is false. |
| <a name="output_private_subnet_ids"></a> [private\_subnet\_ids](#output\_private\_subnet\_ids) | Map of logical private subnet name to subnet ID. |
| <a name="output_public_subnet_ids"></a> [public\_subnet\_ids](#output\_public\_subnet\_ids) | Map of logical public subnet name to subnet ID. |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | ID of the VPC. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with AWS landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
