locals {
  iam_users = toset([
    "developer-1",
    "developer-2",
  ])
}

resource "aws_iam_user" "users" {
  for_each = local.iam_users
  name     = each.value

  tags = {
    ManagedBy = "Terraform"
  }
}
