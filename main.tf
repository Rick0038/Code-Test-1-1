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

module "irsa_role" {
  source   = "./modules/irsa-s3-role"
  for_each = var.teams

  team_name            = each.key
  namespace            = each.value.namespace
  service_account_name = each.value.service_account_name
  oidc_provider_arn    = var.oidc_provider_arn
  bucket_arn           = module.s3_bucket[each.key].bucket_arn
  tags                 = { Team = each.key }
}
