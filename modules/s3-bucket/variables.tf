variable "team_name" {
  description = "Team that owns the bucket. First part of the bucket name."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$", var.team_name))
    error_message = "Team name \"${var.team_name}\" is not valid for a bucket name. Use 3-40 lowercase letters, digits or hyphens, starting and ending with a letter or digit, for example \"pay-team\"."
  }

  validation {
    condition     = !anytrue([for prefix in ["xn--", "sthree-", "amzn-s3-demo-"] : startswith(var.team_name, prefix)])
    error_message = "Team name \"${var.team_name}\" starts with a prefix that S3 reserves (xn--, sthree-, amzn-s3-demo-). Choose another name."
  }
}

variable "account_id" {
  description = "AWS account ID. Second part of the bucket name."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id \"${var.account_id}\" must be a 12-digit AWS account ID."
  }
}

variable "tags" {
  description = "Tags for the bucket, added to the provider default tags."
  type        = map(string)
  default     = {}
}
