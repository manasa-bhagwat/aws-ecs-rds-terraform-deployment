resource "aws_ecs_cluster" "this" {
    name = "${var.project}-${var.environment}-ecs-cluster"

setting {
  name = "containerInsights"
  value = "enabled"
}

tags = {
    Name = "${var.project}-${var.environment}-ecs-cluster"
}
}