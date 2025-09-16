# module "apigateway" {
#   source = "./modules/apigateway"
#   api_name        = var.api_name
#   aws_region      = var.aws_region
#   backend_base_url = var.backend_base_url
#   }

module "APIGatewayMock" {
  source = "./modules/ApigatewayMock"
 aws_region = var.aws_region
api_name  = "${var.api_name}-mock"
# depends_on = [ module.apigateway ]
}

