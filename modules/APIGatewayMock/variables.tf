# Add your variable declarations here


variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "api_name" {
  type    = string
  default = "banking-api-gateway"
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