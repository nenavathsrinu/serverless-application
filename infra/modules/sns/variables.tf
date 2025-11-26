variable "topic_name" {
  type        = string
  description = "Name for the SNS topic."
}

variable "subscriptions" {
  description = "List of subscription endpoints for the topic."
  type = list(object({
    protocol = string
    endpoint = string
  }))
  default = []
}

