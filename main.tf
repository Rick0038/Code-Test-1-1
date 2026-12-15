locals {
  # arn:<partition>:iam::<account_id>:oidc-provider/...
  account_id = split(":", var.oidc_provider_arn)[4]
}

module "s3_bucket" {
  source   = "./modules/s3-bucket"
  for_each = var.teams

  team_name  = each.key
  account_id = local.account_id
  tags       = { Team = each.key }
}
