output "database" {
  description = "DNS name for RDS instance."
  value       = aws_db_instance.mysql.address
}

output "ec2_hosts" {
  description = "Public DNS name for the EC2 instance."
  value       = aws_instance.app[*].public_dns
}

output "load_balancer" {
  description = "DNS name for load balancer"
  value       = module.alb.dns_name
}
