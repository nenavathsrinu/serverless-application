data "archive_file" "package" {
  type        = "zip"
  source_dir  = var.source_path
  output_path = "${path.module}/build/${var.function_name}.zip"
}

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  count              = var.assumed_role_arn == null ? 1 : 0
  name               = "${var.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

resource "aws_lambda_function" "this" {
  function_name = var.function_name
  runtime       = var.runtime
  handler       = var.handler
  role          = var.assumed_role_arn != null ? var.assumed_role_arn : aws_iam_role.this[0].arn
  filename      = data.archive_file.package.output_path
  source_code_hash = data.archive_file.package.output_base64sha256

  environment {
    variables = var.environment
  }
}

resource "aws_lambda_event_source_mapping" "sqs" {
  for_each = { for source in var.event_sources : source.arn => source if source.type == "sqs" }

  event_source_arn = each.value.arn
  function_name    = aws_lambda_function.this.arn
}

resource "aws_iam_role_policy_attachment" "attachments" {
  for_each = { for arn in var.policies : arn => arn }

  role       = aws_lambda_function.this.role
  policy_arn = each.value
}

output "function_name" {
  value = aws_lambda_function.this.function_name
}

output "invoke_arn" {
  value = aws_lambda_function.this.invoke_arn
}

