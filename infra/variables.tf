variable "region" {
  description = "AWS region to deploy resources into."
  type        = string
}

variable "domain_name" {
  description = "Primary domain name for Route53/CloudFront/S3."
  type        = string
}

variable "hosted_zone_id" {
  description = "Route53 hosted zone ID for the domain."
  type        = string
}

variable "acm_cert_arn" {
  description = "ACM certificate ARN (must be in us-east-1 for CloudFront)."
  type        = string
}

variable "alert_subscriptions" {
  description = "SNS subscription endpoints for order notifications."
  type = list(object({
    protocol = string
    endpoint = string
  }))
  default = []
}

