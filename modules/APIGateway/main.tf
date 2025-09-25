
####################
# Variables
####################

####################
# API GW
####################
resource "aws_api_gateway_rest_api" "api" {
  name        = var.api_name
  description = "API Gateway for banking microservice (addBeneficiary, beneficiaries, initiatetransfer)"
}

# Root id
data "aws_api_gateway_resource" "root" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  path        = "/"
}

# Create resources: /addBeneficiary, /beneficiaries, /initiatetransfer
resource "aws_api_gateway_resource" "add_beneficiary" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "addBeneficiary"
}

resource "aws_api_gateway_resource" "beneficiaries" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "beneficiaries"
}

resource "aws_api_gateway_resource" "initiate_transfer" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "initiatetransfer"
}

####################
# Models (request & response)
####################
# Beneficiary request model (example schema - tweak fields/types as needed)
resource "aws_api_gateway_model" "beneficiary_request" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  name        = "BeneficiaryRequest"
  content_type = "application/json"
  schema = <<JSON
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title": "Beneficiary",
  "type": "object",
  "properties": {
    "userId": { "type": "string" },
    "accountNumber": { "type": ["integer","null"] },
    "bankName": { "type": "string" },
    "beneficiaryName": { "type": "string" },
    "accountType": { "type": "string" },
    "transferType": { "type": "string" },
    "transferTypeACH": { "type": "string" },
    "phoneNumber": { "type": "string" },
    "email": { "type": "string" },
    "country": { "type": "string" },
    "currency": { "type": "string" },
    "iban": { "type": "string" },
    "swiftBicCode": { "type": "string" }
  },
  "required": ["userId", "bankName", "beneficiaryName", "accountType", "transferType"]
}
JSON
}

resource "aws_api_gateway_model" "userdetails_request" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  name        = "UserDetailsRequest"
  content_type = "application/json"
  schema = <<JSON
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title": "UserDetails",
  "type": "object",
  "properties": {
    "userId": { "type": "string" }
  },
  "required": ["userId"]
}
JSON
}

resource "aws_api_gateway_model" "transaction_request" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  name        = "TransactionRequest"
  content_type = "application/json"
  schema = <<JSON
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title": "Transaction",
  "type": "object",
  "properties": {
    "transactionId": { "type": "string" },
    "senderAccount": { "type": ["integer","null"] },
    "receiverAccount": { "type": ["integer","null"] },
    "amount": { "type": "number" },
    "transactionType": { "type": "string" },
    "transferType": { "type": "string" },
    "beneficiary": { "$ref": "#/definitions/Beneficiary" },
    "userDetails": { "$ref": "#/definitions/UserDetails" },
    "description": { "type": "string" }
  },
  "required": ["userDetails","amount","transferType"],
  "definitions": {
    "Beneficiary": {
      "type": "object",
      "properties": {
        "id": {"type":"integer"},
        "userId": {"type":"string"}
      }
    },
    "UserDetails": {
      "type": "object",
      "properties": {
        "userId": { "type": "string" }
      }
    }
  }
}
JSON
}

# Response models
resource "aws_api_gateway_model" "beneficiary_response_model" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  name        = "BeneficiaryResponseModel"
  content_type = "application/json"
  schema = <<JSON
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title": "BeneficiaryResponse",
  "type": "object",
  "properties": {
    "message": {"type":"string"},
    "responseCode": {"type":"string"},
    "beneficiary": { "$ref": "#/definitions/Beneficiary" }
  },
  "definitions": {
    "Beneficiary": {
      "type": "object",
      "properties": {
        "userId": {"type":"string"},
        "accountNumber": {"type":["integer","null"]},
        "bankName": {"type":"string"},
        "beneficiaryName": {"type":"string"},
        "accountType": {"type":"string"}
      }
    }
  }
}
JSON
}

resource "aws_api_gateway_model" "beneficiary_list_response_model" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  name        = "BeneficiaryListResponseModel"
  content_type = "application/json"
  schema = <<JSON
{
  "$schema":"http://json-schema.org/draft-04/schema#",
  "title":"BeneficiaryListResponse",
  "type":"object",
  "properties": {
    "message": {"type":"string"},
    "responseCode": {"type":"string"},
    "beneficiarylist": {
      "type":"array",
      "items": {
        "type":"object",
        "properties": {
          "userId":{"type":"string"},
          "accountNumber":{"type":["integer","null"]},
          "bankName":{"type":"string"},
          "beneficiaryName":{"type":"string"}
        }
      }
    }
  }
}
JSON
}

resource "aws_api_gateway_model" "transaction_response_model" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  name        = "TransactionResponseModel"
  content_type = "application/json"
  schema = <<JSON
{
  "$schema":"http://json-schema.org/draft-04/schema#",
  "title":"TransactionResponse",
  "type":"object",
  "properties":{
    "message":{"type":"string"},
    "responseCode":{"type":"string"},
    "transaction": {
      "type":"object",
      "properties": {
        "transactionId":{"type":"string"},
        "amount":{"type":"number"},
        "senderAccount":{"type":["integer","null"]},
        "receiverAccount":{"type":["integer","null"]}
      }
    }
  }
}
JSON
}

####################
# Methods & Integrations - helper template function style
####################
# POST /addBeneficiary
resource "aws_api_gateway_method" "add_beneficiary_post" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.add_beneficiary.id
  http_method   = "POST"
  authorization = "NONE"
  request_models = {
    "application/json" = aws_api_gateway_model.beneficiary_request.name
  }
}

# Integration: HTTP backend (POST)
resource "aws_api_gateway_integration" "add_beneficiary_integration" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.add_beneficiary.id
  http_method             = aws_api_gateway_method.add_beneficiary_post.http_method
  integration_http_method = "POST"
  type                    = "HTTP"
  passthrough_behavior    = "NEVER"
  uri                     = "${var.backend_base_url}/addBeneficiary"

  request_templates = {
    "application/json" = var.request_model_equals_integration_model ? local.add_beneficiary_passthrough : local.add_beneficiary_transform
  }
  
}


# Method Response for addBeneficiary
resource "aws_api_gateway_method_response" "add_beneficiary_200" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.add_beneficiary.id
  http_method = aws_api_gateway_method.add_beneficiary_post.http_method
  status_code = "200"

  response_models = {
    "application/json" = aws_api_gateway_model.beneficiary_response_model.name

  }
}
resource "aws_api_gateway_integration_response" "add_beneficiary_integration_response_200" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.add_beneficiary.id
  http_method = aws_api_gateway_method.add_beneficiary_post.http_method
  status_code = "200"


  response_templates = {
    "application/json" = var.response_model_equals_integration_model ? local.passthrough_response_template : local.add_beneficiary_transform
  }
  depends_on = [
    aws_api_gateway_integration.add_beneficiary_integration
  ]
}
resource "aws_api_gateway_integration_response" "beneficiaries_integration_200" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.beneficiaries.id
  http_method = aws_api_gateway_method.beneficiaries_post.http_method
  status_code = aws_api_gateway_method_response.beneficiaries_200.status_code

  response_templates = {
    "application/json" = var.response_model_equals_integration_model ? local.passthrough_response_template : local.transform_response_template
  }
}
# Integration Response (map backend 200 -> method 200). We assume backend returns JSON with fields message,responseCode, beneficiary


# ------------------------
# POST /beneficiaries
# ------------------------
resource "aws_api_gateway_method" "beneficiaries_post" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.beneficiaries.id
  http_method   = "POST"
  authorization = "NONE"
  request_models = {
    "application/json" = aws_api_gateway_model.userdetails_request.name
  }
}

resource "aws_api_gateway_integration" "beneficiaries_integration" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.beneficiaries.id
  http_method             = aws_api_gateway_method.beneficiaries_post.http_method
  integration_http_method = "POST"
  type                    = "HTTP"
  passthrough_behavior    = "NEVER"
  uri                     = "${var.backend_base_url}/beneficiaries"

  request_templates = {
    "application/json" = var.request_model_equals_integration_model ? local.passthrough_template : local.transform_template
  }
  
}
resource "aws_api_gateway_method_response" "beneficiaries_200" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.beneficiaries.id
  http_method = aws_api_gateway_method.beneficiaries_post.http_method
  status_code = "200"
  response_models = {
    "application/json" = aws_api_gateway_model.beneficiary_list_response_model.name
  }
}


# ------------------------
# POST /initiatetransfer
# ------------------------
resource "aws_api_gateway_method" "initiate_transfer_post" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.initiate_transfer.id
  http_method   = "POST"
  authorization = "NONE"
  request_models = {
    "application/json" = aws_api_gateway_model.transaction_request.name
  }
}

resource "aws_api_gateway_integration" "initiate_transfer_integration" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.initiate_transfer.id
  http_method             = aws_api_gateway_method.initiate_transfer_post.http_method
  integration_http_method = "POST"
  type                    = "HTTP"
  passthrough_behavior    = "NEVER"
  uri                     = "${var.backend_base_url}/initiatetransfer"

  request_templates = {
    "application/json" = <<VTL
## Example: transform the Transaction request to backend expected format
#set($body = $input.json('$'))
{
  "userDetails": { "userId": "$util.escapeJavaScript($body.userDetails.userId)" },
  "senderAccount": $body.senderAccount,
  "receiverAccount": $body.receiverAccount,
  "amount": $body.amount,
  "transferType": "$util.escapeJavaScript($body.transferType)",
  "beneficiaryId": $body.beneficiary.id
}
VTL
  }
}

resource "aws_api_gateway_method_response" "initiate_transfer_200" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.initiate_transfer.id
  http_method = aws_api_gateway_method.initiate_transfer_post.http_method
  status_code = "200"
  response_models = {
    "application/json" = aws_api_gateway_model.transaction_response_model.name
  }
}

resource "aws_api_gateway_integration_response" "initiate_transfer_integration_200" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.initiate_transfer.id
  http_method = aws_api_gateway_method.initiate_transfer_post.http_method
  status_code = aws_api_gateway_method_response.initiate_transfer_200.status_code
  response_templates = {
    "application/json" = <<VTL
$input.json('$')
VTL
  }
}

####################
# Deployment & Stage
####################
resource "aws_api_gateway_deployment" "deployment" {
  depends_on = [
    aws_api_gateway_integration.add_beneficiary_integration,
    aws_api_gateway_integration.beneficiaries_integration,
    aws_api_gateway_integration.initiate_transfer_integration,
    aws_api_gateway_integration_response.add_beneficiary_integration_response_200,
    aws_api_gateway_integration_response.beneficiaries_integration_200,
    aws_api_gateway_integration_response.initiate_transfer_integration_200
  ]
  rest_api_id = aws_api_gateway_rest_api.api.id
  description = "dev deployment"
}

resource "aws_api_gateway_stage" "dev" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  deployment_id = aws_api_gateway_deployment.deployment.id
  stage_name    = "dev"
}

