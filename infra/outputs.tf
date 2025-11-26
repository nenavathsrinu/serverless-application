output "cloudfront_domain" {
  description = "CloudFront distribution domain serving the static site."
  value       = module.edge.cf_domain
}

output "api_invoke_url" {
  description = "Invoke URL for the API Gateway deployment."
  value       = module.api.invoke_url
}

output "orders_table" {
  description = "Name of the DynamoDB table storing orders."
  value       = module.orders_table.table_name
}

output "orders_queue" {
  description = "URL of the SQS queue buffering order processing."
  value       = module.orders_queue.queue_url
}

output "sns_topic" {
  description = "ARN of SNS topic broadcasting order alerts."
  value       = module.sns_alerts.topic_arn
}

