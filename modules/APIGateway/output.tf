output "invoke_url" {
  value = aws_api_gateway_stage.dev.invoke_url
}

####################
# Outputs
####################

# REST API ID
output "rest_api_id" {
  description = "ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.api.id
}

# Resource IDs
output "add_beneficiary_resource_id" {
  description = "Resource ID for /addBeneficiary"
  value       = aws_api_gateway_resource.add_beneficiary.id
}

output "beneficiaries_resource_id" {
  description = "Resource ID for /beneficiaries"
  value       = aws_api_gateway_resource.beneficiaries.id
}

output "initiate_transfer_resource_id" {
  description = "Resource ID for /initiatetransfer"
  value       = aws_api_gateway_resource.initiate_transfer.id
}
output "aws_api_gateway_rest_api_name" {
  description = "Name of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.api.name
}