output "bucket_names" {
  description = "Bucket name for each team."
  value       = { for team, bucket in module.s3_bucket : team => bucket.bucket_name }
}
