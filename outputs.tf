output "db_endpoint" {
  description = "The real hostname. Use it for IAM tokens and sslmode=verify-full."
  value       = aws_db_instance.main.address
}

output "db_alias" {
  description = "The short hostname. Resolves inside the VPC only."
  value       = aws_route53_record.db.fqdn
}

output "db_admin_secret_arn" {
  description = "ARN of the secret that holds the admin password."
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}

output "app_role_arn" {
  description = "Role for the app's ECS task."
  value       = aws_iam_role.app.arn
}

output "app_security_group_id" {
  description = "Attach to anything that needs the database."
  value       = aws_security_group.app.id
}
