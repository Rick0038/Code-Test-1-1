output "bucket_names" {
  description = "Bucket name for each team."
  value       = { for team, bucket in module.s3_bucket : team => bucket.bucket_name }
}

output "role_arns" {
  description = "IAM role ARN for each team."
  value       = { for team, role in module.irsa_role : team => role.role_arn }
}
