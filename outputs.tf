output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Map of logical public subnet name to subnet ID."
  value       = { for k, v in aws_subnet.public : k => v.id }
}

output "private_subnet_ids" {
  description = "Map of logical private subnet name to subnet ID."
  value       = { for k, v in aws_subnet.private : k => v.id }
}

output "nat_gateway_id" {
  description = "ID of the shared NAT Gateway, or null when enable_nat_gateway is false."
  value       = var.enable_nat_gateway ? aws_nat_gateway.this[0].id : null
}
