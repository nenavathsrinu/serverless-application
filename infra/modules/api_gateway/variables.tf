variable "rest_name" {
  type        = string
  description = "Name of the REST API."
}

variable "stage_name" {
  type        = string
  description = "Deployment stage name."
}

variable "integrations" {
  description = "List of method/path to Lambda integrations."
  type = list(object({
    method            = string
    path              = string
    lambda_invoke_arn = string
    function_name     = string
  }))
}

