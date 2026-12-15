# Credentials come from the environment (AWS profile, SSO or variables), never from code.
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "team-bucket-access"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
