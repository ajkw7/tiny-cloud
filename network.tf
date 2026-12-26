data "aws_availability_zones" "available" {
  state = "available"

  # Skip Local Zones, which don't support every RDS instance class.
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# No internet gateway and no NAT gateway. Nothing here needs the internet, and
# a NAT gateway would cost more than everything else here put together.
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true # Both are needed for the private zone in dns.tf.

  tags = { Name = var.name }
}

# Two zones, because RDS insists on a subnet group that spans at least two,
# even for a single instance.
resource "aws_subnet" "private" {
  count = 2

  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = { Name = "${var.name}-private-${count.index}" }
}

# Every VPC comes with a default security group that lets its members
# reach each other. Adopting it without any rules closes that.
resource "aws_default_security_group" "nobody" {
  vpc_id = aws_vpc.main.id
}

# Members of this group may reach the database.
resource "aws_security_group" "app" {
  name        = "${var.name}-app"
  description = "Attach to anything that needs the database"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "db" {
  name        = "${var.name}-db"
  description = "Postgres, reachable from the app group only"
  vpc_id      = aws_vpc.main.id
}

# The source is a group rather than an address range, so it stays correct when
# the app's IP addresses change.
resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

# The database is the only thing the app group may connect to.
resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}
