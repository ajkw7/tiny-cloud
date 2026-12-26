resource "aws_db_subnet_group" "main" {
  name       = var.name
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_db_instance" "main" {
  identifier = var.name

  engine         = "postgres"
  engine_version = "17" # Major only; AWS picks the minor version and patches it.
  instance_class = "db.t4g.micro"

  allocated_storage = 20 # GiB, the gp3 minimum
  storage_type      = "gp3"
  storage_encrypted = true # Can't be switched on later without a rebuild.

  db_name  = "tiny"
  username = "boss"

  # RDS makes up the password and keeps it in Secrets Manager. It never appears in the
  # state file.
  manage_master_user_password = true

  # The app logs in with a short-lived IAM token instead. See iam.tf.
  iam_database_authentication_enabled = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  backup_retention_period = 1

  # DEMO SETTINGS: these two make `tofu destroy` quick, and delete the data for good.
  # In production, flip both, or prepare an interesting story for your next interview.
  skip_final_snapshot = true
  deletion_protection = false
}
