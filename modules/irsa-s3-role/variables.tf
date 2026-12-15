variable "team_name" {
  description = "Team that owns the role. First part of the role name."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace of the service account."
  type        = string
}

variable "service_account_name" {
  description = "Kubernetes service account that may assume the role."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the EKS cluster's IAM OIDC provider."
  type        = string
}

variable "tags" {
  description = "Tags for the role, added to the provider default tags."
  type        = map(string)
  default     = {}
}
