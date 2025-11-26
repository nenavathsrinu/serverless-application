variable "queue_name" {
  type        = string
  description = "Primary SQS queue name."
}

variable "enable_dlq" {
  type        = bool
  description = "Whether to create and attach a dead-letter queue."
  default     = false
}

variable "dlq_max_receive_count" {
  type        = number
  description = "Max receives before messages go to DLQ."
  default     = 5
}

