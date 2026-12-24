import {
  for_each = var.existing_distributions

  to = aws_cloudfront_distribution.client[each.key]
  id = each.value
}
