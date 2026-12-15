variable "team_name" {
  description = "Team that owns the role. First part of the role name."
  type        = string

  validation {
    # IAM role names are limited to 64 characters, and "-s3-access" uses 10.
    condition     = length(var.team_name) <= 54
    error_message = "Team name \"${var.team_name}\" is too long for a role name. Use 54 characters or fewer."
  }
}

variable "namespace" {
  description = "Kubernetes namespace of the service account."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.namespace))
    error_message = "Namespace \"${var.namespace}\" is not a valid Kubernetes namespace. Use up to 63 lowercase letters, digits or hyphens, starting and ending with a letter or digit."
  }
}

variable "service_account_name" {
  description = "Kubernetes service account that may assume the role."
  type        = string

  validation {
    condition     = length(var.service_account_name) <= 253 && can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$", var.service_account_name))
    error_message = "Service account name \"${var.service_account_name}\" is not a valid Kubernetes name. Use up to 253 lowercase letters, digits, hyphens or dots, starting and ending with a letter or digit."
  }
}

variable "oidc_provider_arn" {
  description = "ARN of the EKS cluster's IAM OIDC provider."
  type        = string

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:oidc-provider/oidc\\.eks\\.[a-z0-9-]+\\.amazonaws\\.com(\\.cn)?/id/[A-Za-z0-9]+$", var.oidc_provider_arn))
    error_message = "oidc_provider_arn \"${var.oidc_provider_arn}\" is not an EKS OIDC provider ARN. Use the form arn:aws:iam::<12-digit account>:oidc-provider/oidc.eks.<region>.amazonaws.com/id/<id>."
  }
}

variable "tags" {
  description = "Tags for the role, added to the provider default tags."
  type        = map(string)
  default     = {}
}

variable "bucket_arn" {
  description = "ARN of the bucket whose objects the role may read and write."
  type        = string

  validation {
    # A wildcard here would widen the policy beyond one bucket.
    condition     = can(regex("^arn:aws[a-z-]*:s3:::[a-z0-9][a-z0-9.-]+[a-z0-9]$", var.bucket_arn))
    error_message = "bucket_arn \"${var.bucket_arn}\" must be the ARN of one bucket, without wildcards or a path."
  }
}
