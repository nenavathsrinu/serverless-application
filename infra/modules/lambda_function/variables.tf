variable "function_name" {
  type        = string
  description = "Lambda function name."
}

variable "runtime" {
  type        = string
  description = "Lambda runtime (e.g., python3.11)."
}

variable "handler" {
  type        = string
  description = "Lambda handler entry point."
}

variable "source_path" {
  type        = string
  description = "Path to the Lambda source directory."
}

variable "environment" {
  type        = map(string)
  description = "Environment variables for the Lambda function."
  default     = {}
}

variable "event_sources" {
  type = list(object({
    type = string
    arn  = string
  }))
  description = "Optional event source mappings."
  default     = []
}

variable "policies" {
  type        = list(string)
  description = "IAM policy ARNs to attach to the Lambda role."
  default     = []
}

variable "assumed_role_arn" {
  type        = string
  description = "Optional pre-created role ARN for the Lambda."
  default     = null
}

