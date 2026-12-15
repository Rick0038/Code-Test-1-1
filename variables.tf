variable "aws_region" {
  description = "AWS region for the team buckets."
  type        = string
}

variable "environment" {
  description = "Environment name, used in tags. Matches the folder name under envs/."
  type        = string
}
