terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

# Simulate VPC configuration
resource "local_file" "vpc_config" {
  filename = "${path.module}/output/vpc.json"
  content = jsonencode({
    vpc_id      = "vpc-${random_id.vpc.hex}"
    cidr_block  = var.vpc_cidr
    name        = "${var.project_name}-vpc"
    environment = var.environment
    created_at  = timestamp()
  })
}

# Generate unique VPC ID
resource "random_id" "vpc" {
  byte_length = 8
}

# Simulate 2 Public Subnets
resource "local_file" "public_subnets" {
  count    = 2
  filename = "${path.module}/output/public_subnet_${count.index + 1}.json"

  content = jsonencode({
    subnet_id         = "subnet-public-${random_id.public_subnet[count.index].hex}"
    vpc_id            = "vpc-${random_id.vpc.hex}"
    cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
    availability_zone = "az-${count.index + 1}"
    type              = "public"
    name              = "${var.project_name}-public-${count.index + 1}"
  })

  depends_on = [local_file.vpc_config]
}

resource "random_id" "public_subnet" {
  count       = 2
  byte_length = 8
}

# Simulate 2 Private Subnets
resource "local_file" "private_subnets" {
  count    = 2
  filename = "${path.module}/output/private_subnet_${count.index + 1}.json"

  content = jsonencode({
    subnet_id         = "subnet-private-${random_id.private_subnet[count.index].hex}"
    vpc_id            = "vpc-${random_id.vpc.hex}"
    cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 2)
    availability_zone = "az-${count.index + 1}"
    type              = "private"
    name              = "${var.project_name}-private-${count.index + 1}"
  })

  depends_on = [local_file.vpc_config]
}

resource "random_id" "private_subnet" {
  count       = 2
  byte_length = 8
}

# Simulate Internet Gateway
resource "local_file" "internet_gateway" {
  filename = "${path.module}/output/internet_gateway.json"

  content = jsonencode({
    igw_id = "igw-${random_id.igw.hex}"
    vpc_id = "vpc-${random_id.vpc.hex}"
    name   = "${var.project_name}-igw"
  })

  depends_on = [local_file.vpc_config]
}

resource "random_id" "igw" {
  byte_length = 8
}

# Simulate NAT Gateway
resource "local_file" "nat_gateway" {
  filename = "${path.module}/output/nat_gateway.json"

  content = jsonencode({
    nat_id     = "nat-${random_id.nat.hex}"
    vpc_id     = "vpc-${random_id.vpc.hex}"
    subnet_id  = "subnet-public-${random_id.public_subnet[0].hex}"
    elastic_ip = "203.0.113.${random_integer.nat_ip.result}"
    name       = "${var.project_name}-nat"
  })

  depends_on = [local_file.public_subnets, local_file.internet_gateway]
}

resource "random_id" "nat" {
  byte_length = 8
}

resource "random_integer" "nat_ip" {
  min = 1
  max = 254
}

# Simulate Public Route Table
resource "local_file" "public_route_table" {
  filename = "${path.module}/output/public_route_table.json"

  content = jsonencode({
    route_table_id = "rtb-public-${random_id.public_rt.hex}"
    vpc_id         = "vpc-${random_id.vpc.hex}"
    routes = [
      {
        destination = "0.0.0.0/0"
        target      = "igw-${random_id.igw.hex}"
      }
    ]
    associated_subnets = [
      "subnet-public-${random_id.public_subnet[0].hex}",
      "subnet-public-${random_id.public_subnet[1].hex}"
    ]
    name = "${var.project_name}-public-rt"
  })

  depends_on = [local_file.internet_gateway, local_file.public_subnets]
}

resource "random_id" "public_rt" {
  byte_length = 8
}

# Simulate Private Route Table
resource "local_file" "private_route_table" {
  filename = "${path.module}/output/private_route_table.json"

  content = jsonencode({
    route_table_id = "rtb-private-${random_id.private_rt.hex}"
    vpc_id         = "vpc-${random_id.vpc.hex}"
    routes = [
      {
        destination = "0.0.0.0/0"
        target      = "nat-${random_id.nat.hex}"
      }
    ]
    associated_subnets = [
      "subnet-private-${random_id.private_subnet[0].hex}",
      "subnet-private-${random_id.private_subnet[1].hex}"
    ]
    name = "${var.project_name}-private-rt"
  })

  depends_on = [local_file.nat_gateway, local_file.private_subnets]
}

resource "random_id" "private_rt" {
  byte_length = 8
}

# Summary file
resource "local_file" "infrastructure_summary" {
  filename = "${path.module}/output/INFRASTRUCTURE_SUMMARY.txt"

  content = <<-EOT
    ===================================
    INFRASTRUCTURE SUMMARY
    ===================================
    Project: ${var.project_name}
    Environment: ${var.environment}
    VPC CIDR: ${var.vpc_cidr}

    VPC ID: vpc-${random_id.vpc.hex}

    PUBLIC SUBNETS:
    - ${cidrsubnet(var.vpc_cidr, 8, 0)} (AZ-1)
    - ${cidrsubnet(var.vpc_cidr, 8, 1)} (AZ-2)

    PRIVATE SUBNETS:
    - ${cidrsubnet(var.vpc_cidr, 8, 2)} (AZ-1)
    - ${cidrsubnet(var.vpc_cidr, 8, 3)} (AZ-2)

    INTERNET GATEWAY: igw-${random_id.igw.hex}
    NAT GATEWAY: nat-${random_id.nat.hex}
    NAT Public IP: 203.0.113.${random_integer.nat_ip.result}

    Route Tables:
    - Public: rtb-public-${random_id.public_rt.hex}
    - Private: rtb-private-${random_id.private_rt.hex}

    Created: ${timestamp()}
    ===================================
  EOT

  depends_on = [
    local_file.vpc_config,
    local_file.public_subnets,
    local_file.private_subnets,
    local_file.internet_gateway,
    local_file.nat_gateway,
    local_file.public_route_table,
    local_file.private_route_table
  ]
}