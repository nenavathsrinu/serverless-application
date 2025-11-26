terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "edge" {
  source          = "./modules/networking/route53_cloudfront_s3"
  domain_name     = var.domain_name
  hosted_zone_id  = var.hosted_zone_id
  certificate_arn = var.acm_cert_arn
}

module "orders_table" {
  source        = "./modules/dynamodb"
  table_name    = "ProductOrders"
  partition_key = "orderId"
}

module "orders_queue" {
  source     = "./modules/sqs"
  queue_name = "ProductOrdersQueue"
  enable_dlq = true
}

module "sns_alerts" {
  source        = "./modules/sns"
  topic_name    = "OrderNotificationTopic"
  subscriptions = var.alert_subscriptions
}

module "iam" {
  source           = "./modules/iam"
  orders_table_arn = module.orders_table.table_arn
  orders_queue_arn = module.orders_queue.queue_arn
  sns_topic_arn    = module.sns_alerts.topic_arn
}

module "submit_lambda" {
  source        = "./modules/lambda_function"
  function_name = "SubmitOrderFunction"
  handler       = "app.lambda_handler"
  runtime       = "python3.11"
  source_path   = "../src/submit_order"

  environment = {
    QUEUE_URL = module.orders_queue.queue_url
  }

  policies = [
    module.iam.submit_policy_arn,
    module.iam.cloudwatch_logs_policy_arn,
  ]
}

module "process_lambda" {
  source        = "./modules/lambda_function"
  function_name = "ProcessOrderFunction"
  handler       = "app.lambda_handler"
  runtime       = "python3.11"
  source_path   = "../src/process_order"

  environment = {
    TABLE_NAME = module.orders_table.table_name
    SNS_TOPIC  = module.sns_alerts.topic_arn
  }

  event_sources = [
    {
      type = "sqs"
      arn  = module.orders_queue.queue_arn
    }
  ]

  policies = [
    module.iam.process_policy_arn,
    module.iam.cloudwatch_logs_policy_arn,
  ]
}

module "get_lambda" {
  source        = "./modules/lambda_function"
  function_name = "GetOrdersFunction"
  handler       = "app.lambda_handler"
  runtime       = "python3.11"
  source_path   = "../src/get_orders"

  environment = {
    TABLE_NAME = module.orders_table.table_name
  }

  policies = [
    module.iam.get_policy_arn,
    module.iam.cloudwatch_logs_policy_arn,
  ]
}

module "api" {
  source    = "./modules/api_gateway"
  rest_name = "OrderApi"
  stage_name = "prod"

  integrations = [
    {
      method            = "POST"
      path              = "orders"
      lambda_invoke_arn = module.submit_lambda.invoke_arn
      function_name     = module.submit_lambda.function_name
    },
    {
      method            = "GET"
      path              = "orders"
      lambda_invoke_arn = module.get_lambda.invoke_arn
      function_name     = module.get_lambda.function_name
    },
  ]
}

