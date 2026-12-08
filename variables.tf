variable "vpc_name" {
  description = "Name of the VPC. Used as the Name tag on the VPC and as a prefix for related resources."
  type        = string
}

variable "vpc_cidr_block" {
  description = "IPv4 CIDR block for the VPC (e.g. \"10.0.0.0/16\")."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "vpc_cidr_block must be a valid IPv4 CIDR block."
  }
}

variable "enable_dns_support" {
  description = "Whether DNS resolution is supported for the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Whether instances with a public IP get a corresponding public DNS hostname."
  type        = bool
  default     = true
}

variable "public_subnets" {
  description = <<-EOT
    Map of public subnets to create, keyed by a logical subnet name.

    Each object supports:
    - `cidr_block`        (required) IPv4 CIDR block for the subnet.
    - `availability_zone` (required) Availability zone the subnet is created in.

    Public subnets get `map_public_ip_on_launch = true` and are associated with the
    public route table (default route via the Internet Gateway).
  EOT
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))

  validation {
    condition     = length(var.public_subnets) > 0
    error_message = "At least one public subnet must be defined."
  }
}

variable "private_subnets" {
  description = <<-EOT
    Map of private subnets to create, keyed by a logical subnet name.

    Each object supports:
    - `cidr_block`        (required) IPv4 CIDR block for the subnet.
    - `availability_zone` (required) Availability zone the subnet is created in.

    Private subnets are associated with the private route table (default route via
    the shared NAT Gateway, when `enable_nat_gateway` is true).
  EOT
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))

  validation {
    condition     = length(var.private_subnets) > 0
    error_message = "At least one private subnet must be defined."
  }
}

variable "enable_nat_gateway" {
  description = <<-EOT
    Whether to create a NAT Gateway for private subnet egress.

    v1.0.0 creates exactly one shared NAT Gateway, placed in the first public subnet
    (by sorted logical name), and routes every private subnet through it. This is a
    deliberate cost/simplicity tradeoff for v1.0.0: one NAT Gateway rather than one per
    Availability Zone. It is cheaper to run but means private-subnet egress in every AZ
    depends on the AZ that hosts the single NAT Gateway. See the README for details.
  EOT
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}
