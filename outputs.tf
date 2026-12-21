output "website_url" {
  description = "Open this in your browser (wait ~1 minute after apply)"
  value       = "http://${aws_instance.web.public_ip}"
}

output "public_ip" {
  value = aws_instance.web.public_ip
}

output "vpc_id" {
  value = aws_vpc.main.id
}
