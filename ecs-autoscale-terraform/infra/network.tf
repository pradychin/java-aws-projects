# Internet Gateway (optional)
resource "aws_internet_gateway" "this" {
  count  = var.manage_igw ? 1 : 0
  vpc_id = local.vpc_id
  tags   = { Name = "${var.app_name}-igw" }
}

# Public route table with default route to IGW
resource "aws_route_table" "public" {
  count  = var.manage_igw ? 1 : 0
  vpc_id = local.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this[0].id
  }

  tags = { Name = "${var.app_name}-public-rt" }
}

# Associate the public route table with exactly the two chosen subnets
resource "aws_route_table_association" "public" {
  for_each       = var.manage_igw ? toset(local.chosen_public_subnets) : []
  subnet_id      = each.key
  route_table_id = aws_route_table.public[0].id
}
