variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "api_name" {
  type    = string
  default = "banking-api-gateway"
}
variable "backend_base_url" {
  type        = string
  description = "Base URL for integration backend (e.g. https://my-alb-xxxx.us-east-1.elb.amazonaws.com)"

}
