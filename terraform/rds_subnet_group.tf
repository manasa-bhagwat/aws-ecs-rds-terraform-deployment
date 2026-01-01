resource "aws_db_subnet_group" "this" {
  name        = "${var.project}-${var.environment}-db-subnet-group"
  description = "DB subnet group for ${var.project} ${var.environment}"

  subnet_ids = [
    for subnet in aws_subnet.private_db : subnet.id
  ]

  tags = {
    Name = "${var.project}-${var.environment}-db-subnet-group"
  }
}
