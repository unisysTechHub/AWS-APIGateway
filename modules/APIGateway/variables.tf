variable "aws_region" {
  type        = string
  description = "AWS region where resources are deployed"
}


variable "api_name" {
  type    = string
  default = "banking-api-gateway"
}

variable "backend_base_url" {
  type        = string
  description = "Base URL for integration backend (e.g. https://my-alb-xxxx.us-east-1.elb.amazonaws.com)"

}

# If true, request model and integration request model are identical (pass-through)
variable "request_model_equals_integration_model" {
  type    = bool
  default = true
}
variable "response_model_equals_integration_model" {
  description = "Whether the response model matches the integration model"
  type        = bool
  default     = true
}