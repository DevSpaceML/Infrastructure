
provider "aws" {
  region = "us-east-1"
  profile = "devops"
}

/* --- Public facing ec2 and subnet for static corp site --- */

data "aws_availability_zones" "available"{
	state = "available"
}

locals {
  name    = regex("^[^.]+", var.domain)
  prefix  = "${local.name}-${var.environment}"
  max_azs = 2

  tags = merge(var.tags, {
    Name        = "${local.prefix}"
    Environment = "${var.environment}"
  })

  azs = slice(data.aws_availability_zones.available.names, 0, local.max_azs)

  subnets = merge(
    [
      for tiername, t in var.subnet_tiers: {
        for i, az in local.azs: "${tiername}-${az}" => {
          tier = tiername
          az   = az
          internet = t.routing
          tags = t.tags
          cidr = cidrsubnet(var.cidr, var.subnet_newbits, t.index*local.max_azs + i)
        }
      }
    ]...)

   /* NAT AZs */ 
   nat_azs = var.nat_mode == "per_az" ? local.azs : (var.nat_mode == "single" ? [local.azs[0]] : [])

   sg_ingress = merge([
     for sgname, sg in var.security_groups: {
       for k,r in sg.ingress : "${sgname}-${k}" => merge(r, {sgname = sgname})
     }
   ]...)

   sg_egress = merge([
      for sgname, sg in var.security_groups: {
        for k,r in sg.egress : "${sgname}-${k}" => merge(r, {sgname = sgname})
      }
    ]...)

}

/* --- Shared Resources --- */

resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
}

resource "aws_internet_gateway" "this" {
  depends_on = [ aws_vpc.this ]

  count      = anytrue([for t in values(var.subnet_tiers) : t.routing == "igw"]) ? 1 : 0
  vpc_id     = aws_vpc.this.i
  tags = merge(local.tags, { Name = local.name})
}

resource "aws_eip" "nat" {
  for_each = toset(local.nat_azs)
  domain = "vpc"

  tags   = merge(local.tags, { Name = "${local.name}-nat-${each.key}" })
}

resource "aws_nat_gateway" "this" {
  depends_on = [ aws_internet_gateway.this ]

  for_each      = toset(local.nat_azs)
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.this["${var.nat_tier}-${each.key}"].id

  tags = merge(local.tags, { Name = "${local.name}-nat-${each.key}" })
}

# --- subnets and routing --- #

resource "aws_subnet" "this" {
  for_each                = local.subnets
  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = merge(local.tags, each.value.tags, {
     Name = "${local.name}-${each.key}"
    })
}

resource "aws_route_table" "this" {
  for_each = local.subnets
  vpc_id = aws_vpc.this.id

  tags =  merge( local.tags, {
    Name = "${local.name}-${each.key}"
    Tier = each.value.tier
  })
}

resource "aws_route_table_association" "this" {
  for_each       = aws_subnet.this
  subnet_id      = each.value.id
  route_table_id = aws_route_table.this[each.key].id
}

/* security groups and rules */

resource "aws_security_group" "this" {
  for_each = var.security_groups
  
  name        = "${local.name}-${each.key}"
  vpc_id      = aws_vpc.this.id
  description = each.value.description

  tags = merge(local.tags, { Name = "${local.name}-${each.key}" })
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = local.sg_ingress

  security_group_id = aws_security_group.this[each.value.sgname].id
  cidr_ipv4         = try(each.value.cidr_ipv4, null)
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.protocol
  referenced_security_group_id = (
    try(each.value.self == true, false) ? aws_security_group.this[each.value.sgname].id :
    try(each.value.peer != null, false) ? aws_security_group.this[each.value.peer].id :
    null
  )
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = local.sg_egress
  
  security_group_id        = aws_security_group.this[each.value.sgname].id
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  ip_protocol              = each.value.protocol
  cidr_ipv4                = try(each.value.cidr_ipv4, null)
  referenced_security_group_id = (
    try(each.value.self == true, false) ? aws_security_group.this[each.value.sgname].id :
    try(each.value.peer != null, false) ? aws_security_group.this[each.value.peer].id :
    null
  )
}

resource "aws_vpc_security_group_egress_rule" "all" {
  for_each = { for k, v in var.security_groups : k => v if v.egress_all  }

  security_group_id = aws_security_group.this[each.key].id
  description       = "allow all outbound"
  ip_protocol       = -1
  cidr_ipv4         = "0.0.0.0/0"
}
