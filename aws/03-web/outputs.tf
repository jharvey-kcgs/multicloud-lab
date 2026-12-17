output "public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = aws_instance.lab.public_ip
}

output "url" {
  description = "The HTTP URL to access the web server"
  value       = "http://${aws_instance.lab.public_ip}"
}