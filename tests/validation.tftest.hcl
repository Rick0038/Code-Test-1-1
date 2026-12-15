# Run with: terraform test. The provider is mocked, so no AWS account is needed.

mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{}"
    }
  }
}

variables {
  aws_region        = "eu-west-1"
  environment       = "test"
  oidc_provider_arn = "arn:aws:iam::111122223333:oidc-provider/oidc.eks.eu-west-1.amazonaws.com/id/EXAMPLE"

  teams = {
    payments = {
      namespace            = "payments"
      service_account_name = "payments-api"
    }
  }

  # Inputs of the modules. Each run below changes one of them.
  team_name            = "payments"
  account_id           = "111122223333"
  namespace            = "payments"
  service_account_name = "payments-api"
  bucket_arn           = "arn:aws:s3:::payments-111122223333"
}

run "valid_input" {
  command = plan

  assert {
    condition     = output.bucket_names["payments"] == "payments-111122223333"
    error_message = "The bucket name must be <team>-<account_id>."
  }
}

run "least_privilege" {
  command = plan

  module {
    source = "./modules/irsa-s3-role"
  }

  assert {
    condition = toset(data.aws_iam_policy_document.s3_objects.statement[0].actions) == toset([
      "s3:GetObject", "s3:PutObject", "s3:AbortMultipartUpload",
    ])
    error_message = "The role must get object read and write actions only."
  }

  assert {
    condition     = toset(data.aws_iam_policy_document.s3_objects.statement[0].resources) == toset(["arn:aws:s3:::payments-111122223333/*"])
    error_message = "The role must reach only the objects of its own bucket."
  }

  assert {
    condition = anytrue([
      for c in data.aws_iam_policy_document.trust.statement[0].condition :
      c.test == "StringEquals" && endswith(c.variable, ":sub") && toset(c.values) == toset(["system:serviceaccount:payments:payments-api"])
    ])
    error_message = "Only the team's service account may assume the role."
  }
}

run "bad_team_name" {
  command = plan

  module {
    source = "./modules/s3-bucket"
  }

  variables {
    team_name = "Pay_Team"
  }

  expect_failures = [var.team_name]
}

run "reserved_team_name_prefix" {
  command = plan

  module {
    source = "./modules/s3-bucket"
  }

  variables {
    team_name = "sthree-pay"
  }

  expect_failures = [var.team_name]
}

run "bad_account_id" {
  command = plan

  module {
    source = "./modules/s3-bucket"
  }

  variables {
    account_id = "1234"
  }

  expect_failures = [var.account_id]
}

run "team_name_too_long_for_role" {
  command = plan

  module {
    source = "./modules/irsa-s3-role"
  }

  variables {
    team_name = "a-very-long-team-name-that-does-not-fit-into-a-role-name"
  }

  expect_failures = [var.team_name]
}

run "bad_namespace" {
  command = plan

  module {
    source = "./modules/irsa-s3-role"
  }

  variables {
    namespace = "Payments"
  }

  expect_failures = [var.namespace]
}

run "wildcard_service_account" {
  command = plan

  module {
    source = "./modules/irsa-s3-role"
  }

  variables {
    service_account_name = "*"
  }

  expect_failures = [var.service_account_name]
}

run "bad_oidc_provider_arn" {
  command = plan

  variables {
    oidc_provider_arn = "not-an-arn"
  }

  expect_failures = [var.oidc_provider_arn]
}

run "wildcard_bucket_arn" {
  command = plan

  module {
    source = "./modules/irsa-s3-role"
  }

  variables {
    bucket_arn = "arn:aws:s3:::*"
  }

  expect_failures = [var.bucket_arn]
}
