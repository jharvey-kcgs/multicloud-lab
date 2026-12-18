output "public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = aws_instance.lab.public_ip
}

output "s3_name" {
  description = "The name of the S3 bucket"
  value       = aws_s3_bucket.lab.bucket
}