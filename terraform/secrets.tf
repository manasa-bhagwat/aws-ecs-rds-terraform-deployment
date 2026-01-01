resource "aws_secretsmanager_secret" "db" {
  name        = "${var.project}/${var.environment}/db/postgres"
  description = "PostgreSQL credentials for ${var.project} ${var.environment}"

  tags = {
    Name = "${var.project}-${var.environment}-db-secret"
  }
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id

  secret_string = jsonencode({
    username = aws_db_instance.this.username
    password = var.db_password
    jdbc_url = "jdbc:postgresql://${aws_db_instance.this.address}:5432/${aws_db_instance.this.db_name}"
  })
}

