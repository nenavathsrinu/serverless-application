variable "orders_table_arn" {
  type = string
}

variable "orders_queue_arn" {
  type = string
}

variable "sns_topic_arn" {
  type = string
}

data "aws_iam_policy_document" "submit" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [var.orders_queue_arn]
  }
}

data "aws_iam_policy_document" "process" {
  statement {
    actions   = ["sqs:ReceiveMessage", "sqs:DeleteMessage"]
    resources = [var.orders_queue_arn]
  }

  statement {
    actions   = ["dynamodb:PutItem"]
    resources = [var.orders_table_arn]
  }

  statement {
    actions   = ["sns:Publish"]
    resources = [var.sns_topic_arn]
  }
}

data "aws_iam_policy_document" "get" {
  statement {
    actions   = ["dynamodb:Scan"]
    resources = [var.orders_table_arn]
  }
}

data "aws_iam_policy_document" "logs" {
  statement {
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }
}

resource "aws_iam_policy" "submit" {
  name   = "SubmitOrderPolicy"
  policy = data.aws_iam_policy_document.submit.json
}

resource "aws_iam_policy" "process" {
  name   = "ProcessOrderPolicy"
  policy = data.aws_iam_policy_document.process.json
}

resource "aws_iam_policy" "get" {
  name   = "GetOrdersPolicy"
  policy = data.aws_iam_policy_document.get.json
}

resource "aws_iam_policy" "logs" {
  name   = "LambdaCloudWatchLogs"
  policy = data.aws_iam_policy_document.logs.json
}

output "submit_policy_arn" {
  value = aws_iam_policy.submit.arn
}

output "process_policy_arn" {
  value = aws_iam_policy.process.arn
}

output "get_policy_arn" {
  value = aws_iam_policy.get.arn
}

output "cloudwatch_logs_policy_arn" {
  value = aws_iam_policy.logs.arn
}

