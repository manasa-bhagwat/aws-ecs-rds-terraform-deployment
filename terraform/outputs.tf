# output "alb_dns_name" {
#   description = "Public DNS name of the Application Load Balancer"
#   value       = aws_lb.this.dns_name
# }

output "application_url" {
  description = "HTTP endpoint of the application"
  value       = "http://${aws_lb.this.dns_name}"
}
