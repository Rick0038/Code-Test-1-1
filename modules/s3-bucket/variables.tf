variable "team_name" {
  description = "Team that owns the bucket. First part of the bucket name."
  type        = string
}

variable "account_id" {
  description = "AWS account ID. Second part of the bucket name."
  type        = string
}

variable "tags" {
  description = "Tags for the bucket, added to the provider default tags."
  type        = map(string)
  default     = {}
}
