module "APIGatewayMock" {
  source = "./modules/ApigatewayMock"
 aws_region = var.aws_region
api_name  = "${var.api_name}-mock"
# depends_on = [ module.apigateway ]
}

module "apigateway" {
  source = "./modules/apigateway"
  api_name        = var.api_name
  aws_region      = var.aws_region
  backend_base_url = module.APIGatewayMock.invoke_url
  depends_on = [ module.APIGatewayMock ]
  }

# module "APIGatewayMock" {
#   source = "./modules/ApigatewayMock"
#  aws_region = var.aws_region
# api_name  = "${var.api_name}-mock"
# # depends_on = [ module.apigateway ]
# }

