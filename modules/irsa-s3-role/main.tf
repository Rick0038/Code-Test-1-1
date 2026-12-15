locals {
  # Issuer host and path, taken from the ARN so the two cannot disagree.
  oidc_issuer = split("oidc-provider/", var.oidc_provider_arn)[1]
}

data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    # StringEquals, never StringLike: only this one service account.
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer}:sub"
      values   = ["system:serviceaccount:${var.namespace}:${var.service_account_name}"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_issuer}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.team_name}-s3-access"
  assume_role_policy = data.aws_iam_policy_document.trust.json
  tags               = var.tags
}

# Objects only. No delete, no list, nothing on the bucket itself.
data "aws_iam_policy_document" "s3_objects" {
  statement {
    sid    = "ReadWriteTeamObjects"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
    ]

    resources = ["${var.bucket_arn}/*"]
  }
}

resource "aws_iam_role_policy" "s3_objects" {
  name   = "s3-objects"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.s3_objects.json
}
