variable "aws_region" {
  description = "AWS region for the team buckets."
  type        = string
}

variable "environment" {
  description = "Environment name, used in tags. Matches the folder name under envs/."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the EKS cluster's IAM OIDC provider."
  type        = string
}

variable "teams" {
  description = "Teams that get a bucket. The key is the team name."
  type = map(object({
    namespace            = string
    service_account_name = string
  }))
}
