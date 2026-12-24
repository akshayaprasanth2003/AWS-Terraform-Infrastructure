output "iam_user_names" {
  description = "Names of the created IAM users"
  value       = [for user in aws_iam_user.users : user.name]
}

output "iam_user_arns" {
  description = "ARNs of the created IAM users"
  value       = { for name, user in aws_iam_user.users : name => user.arn }
}
