# A private zone: it only resolves inside the VPC, so there's no domain to buy.
resource "aws_route53_zone" "private" {
  name = "${var.name}.internal"

  vpc {
    vpc_id = aws_vpc.main.id
  }
}

# A short, stable alias. It is not on the TLS certificate, so use the real hostname
# (output db_endpoint) with sslmode=verify-full and for signing IAM tokens.
resource "aws_route53_record" "db" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "db"
  type    = "CNAME"
  ttl     = 60
  records = [aws_db_instance.main.address]
}
