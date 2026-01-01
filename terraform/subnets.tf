data "aws_availability_zones" "available" {
    state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)

  public_subnets = {
    "public-a" = {
      cidr = "10.0.1.0/24"
      az   = local.azs[0]
    }
    "public-b" = {
      cidr = "10.0.2.0/24"
      az   = local.azs[1]
    }
  }

  app_subnets = {
    "app-a" = {
      cidr = "10.0.11.0/24"
      az   = local.azs[0]
    }
    "app-b" = {
      cidr = "10.0.12.0/24"
      az   = local.azs[1]
    }
  }

  db_subnets = {
    "db-a" = {
      cidr = "10.0.21.0/24"
      az   = local.azs[0]
    }
    "db-b" = {
      cidr = "10.0.22.0/24"
      az   = local.azs[1]
    }
  }
}


resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project}-${var.environment}-public-${each.key}"
  }
}

resource "aws_subnet" "private_app" {
  for_each = local.app_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = {
    Name = "${var.project}-${var.environment}-private-app-${each.key}"
  }
}

resource "aws_subnet" "private_db" {
  for_each = local.db_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = {
    Name = "${var.project}-${var.environment}-private-db-${each.key}"
  }
}


