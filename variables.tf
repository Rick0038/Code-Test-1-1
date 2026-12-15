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

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:oidc-provider/oidc\\.eks\\.[a-z0-9-]+\\.amazonaws\\.com(\\.cn)?/id/[A-Za-z0-9]+$", var.oidc_provider_arn))
    error_message = "oidc_provider_arn \"${var.oidc_provider_arn}\" is not an EKS OIDC provider ARN. Use the form arn:aws:iam::<12-digit account>:oidc-provider/oidc.eks.<region>.amazonaws.com/id/<id>."
  }
}

variable "teams" {
  description = "Teams that get a bucket. The key is the team name."
  type = map(object({
    namespace            = string
    service_account_name = string
  }))
}
