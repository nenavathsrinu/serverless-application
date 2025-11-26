variable "table_name" {
  type        = string
  description = "Name of the DynamoDB table."
}

variable "partition_key" {
  type        = string
  description = "Partition key attribute for the table."
}

