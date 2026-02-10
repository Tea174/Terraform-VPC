output "vpc_id" {
  description = "VPC ID"
  value       = "vpc-${random_id.vpc.hex}"
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = var.vpc_cidr
}

output "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks"
  value = [
    cidrsubnet(var.vpc_cidr, 8, 0),
    cidrsubnet(var.vpc_cidr, 8, 1)
  ]
}

output "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks"
  value = [
    cidrsubnet(var.vpc_cidr, 8, 2),
    cidrsubnet(var.vpc_cidr, 8, 3)
  ]
}

output "nat_gateway_ip" {
  description = "NAT Gateway public IP"
  value       = "203.0.113.${random_integer.nat_ip.result}"
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = "igw-${random_id.igw.hex}"
}

output "summary_file" {
  description = "Path to infrastructure summary"
  value       = "${path.module}/output/INFRASTRUCTURE_SUMMARY.txt"
}