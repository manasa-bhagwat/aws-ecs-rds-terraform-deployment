variable "project" {
  default = "queryless-data-viewer"
}

variable "environment" {
  default = "prod"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "db_password" {
  description = "Master password for RDS PostgreSQL"
  type        = string
  sensitive   = true
}

variable "app_image" {
  description = "ECR image URI for the application"
  type        = string
}
