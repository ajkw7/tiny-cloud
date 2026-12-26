# Runs against a mocked AWS, so it needs no account or credentials.
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["us-east-1a", "us-east-1b", "us-east-1c"] }
  }

  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }

  mock_resource "aws_db_instance" {
    defaults = {
      resource_id = "db-TINY"
      address     = "tiny.example.us-east-1.rds.amazonaws.com"
      master_user_secret = [{
        secret_arn    = "arn:aws:secretsmanager:us-east-1:123456789012:secret:mock"
        secret_status = "active"
        kms_key_id    = "mock-key"
      }]
    }
  }
}

run "database_is_private" {
  assert {
    condition     = !aws_db_instance.main.publicly_accessible
    error_message = "The database must not be publicly accessible."
  }

  assert {
    condition     = aws_db_instance.main.storage_encrypted
    error_message = "Storage must be encrypted."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.db_from_app.referenced_security_group_id == aws_security_group.app.id && aws_vpc_security_group_ingress_rule.db_from_app.cidr_ipv4 == null
    error_message = "Only the app group may reach Postgres."
  }

  assert {
    condition     = length(distinct(aws_subnet.private[*].availability_zone)) == 2
    error_message = "RDS needs subnets in two availability zones."
  }
}

run "app_role_is_least_privilege" {
  assert {
    condition = jsondecode(aws_iam_role_policy.db_connect.policy).Statement == [{
      Effect   = "Allow"
      Action   = "rds-db:connect"
      Resource = "arn:aws:rds-db:us-east-1:123456789012:dbuser:db-TINY/app"
    }]
    error_message = "The app role should connect as one user to one database, and nothing else."
  }
}

run "invalid_name_is_rejected" {
  command = plan

  variables {
    name = "TINY CLOUD"
  }

  expect_failures = [var.name]
}
