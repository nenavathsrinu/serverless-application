resource "aws_api_gateway_rest_api" "this" {
  name = var.rest_name
}

resource "aws_api_gateway_resource" "paths" {
  for_each    = { for integ in var.integrations : integ.path => integ }
  rest_api_id = aws_api_gateway_rest_api.this.id
  parent_id   = aws_api_gateway_rest_api.this.root_resource_id
  path_part   = each.value.path
}

resource "aws_api_gateway_method" "this" {
  for_each    = { for integ in var.integrations : "${integ.method}_${integ.path}" => integ }
  rest_api_id = aws_api_gateway_rest_api.this.id
  resource_id = aws_api_gateway_resource.paths[each.value.path].id
  http_method = upper(each.value.method)
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "lambda" {
  for_each                = aws_api_gateway_method.this
  rest_api_id             = each.value.rest_api_id
  resource_id             = each.value.resource_id
  http_method             = each.value.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = var.integrations[index(keys(aws_api_gateway_method.this), each.key)].lambda_invoke_arn
}

resource "aws_lambda_permission" "allow_api" {
  for_each = aws_api_gateway_method.this

  statement_id  = "AllowAPIGatewayInvoke-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = var.integrations[index(keys(aws_api_gateway_method.this), each.key)].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.this.execution_arn}/*/${each.value.http_method}/${var.integrations[index(keys(aws_api_gateway_method.this), each.key)].path}"
}

resource "aws_api_gateway_deployment" "this" {
  depends_on  = [aws_api_gateway_integration.lambda]
  rest_api_id = aws_api_gateway_rest_api.this.id
  stage_name  = var.stage_name
}

output "invoke_url" {
  value = aws_api_gateway_deployment.this.invoke_url
}

