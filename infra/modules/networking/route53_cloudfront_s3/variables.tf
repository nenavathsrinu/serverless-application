variable "domain_name" {
  type        = string
  description = "Fully qualified domain name used for S3/CloudFront."
}

variable "hosted_zone_id" {
  type        = string
  description = "Route53 hosted zone ID for the domain."
}

variable "certificate_arn" {
  type        = string
  description = "ACM certificate ARN in us-east-1 for CloudFront."
}

