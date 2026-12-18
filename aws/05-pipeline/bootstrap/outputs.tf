output "plan_role_arn" {
  description = "Use this ARN in your Pull Request workflow job"
  value       = aws_iam_role.github_plan.arn
}

output "apply_role_arn" {
  description = "Use this ARN in your main branch deploy/destroy workflow job"
  value       = aws_iam_role.github_apply.arn
}

output "state_bucket_name" {
  description = "S3 bucket name for storing Terraform remote state"
  value       = aws_s3_bucket.tfstate.bucket
}