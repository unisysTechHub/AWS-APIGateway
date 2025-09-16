####################
# API GW
####################


# Create resources: /addBeneficiary, /beneficiaries, /initiatetransfer

####################
# POST /addBeneficiary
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
resource "aws_api_gateway_method" "add_beneficiary_gateway_method_mock" {
  rest_api_id   =aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.add_beneficiary.id
http_method   = "POST"
  authorization = "NONE"
}
resource "aws_api_gateway_integration" "add_beneficiary_mock" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.add_beneficiary.id
http_method   = aws_api_gateway_method.add_beneficiary_gateway_method_mock.http_method
  type                    = "MOCK"
  request_templates = {
    "application/json" = <<EOT
{
  "statusCode": 200
}
EOT
  }
}

resource "aws_api_gateway_method_response" "add_beneficiary_200_mock" {
  rest_api_id =aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.add_beneficiary.id
http_method   = "POST"
  status_code = "200"
  response_models = {
    "application/json" = aws_api_gateway_model.beneficiary_response_model.name

  }
}

resource "aws_api_gateway_integration_response" "add_beneficiary_mock_200" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.add_beneficiary.id
http_method   = "POST"
  status_code = aws_api_gateway_method_response.add_beneficiary_200_mock.status_code
  response_templates = {
    "application/json" = <<EOT
{
  "message": "Beneficiary added successfully",
  "responseCode": "200",
  "beneficiary": {
    "userId": "mockUser",
    "accountNumber": 123456789,
    "bankName": "Mock Bank",
    "beneficiaryName": "John Doe",
    "accountType": "SAVINGS"
  }
}
EOT
  }
}

####################
# POST /beneficiaries
####################
resource "aws_api_gateway_method" "beneficiaries_gateway_method_mock" {
  rest_api_id   =aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.beneficiaries.id
http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "beneficiaries_integration_mock" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.beneficiaries.id
http_method   = "POST"
  type                    = "MOCK"
  request_templates = {
    "application/json" = <<EOT
{
  "userid": "mockUser"
}
EOT
  }
}

resource "aws_api_gateway_method_response" "beneficiaries_200_mock" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.beneficiaries.id
http_method   = aws_api_gateway_method.beneficiaries_gateway_method_mock.http_method
  status_code = "200"
  response_models = {
    "application/json" = aws_api_gateway_model.beneficiary_list_response_model.name

  }
}

resource "aws_api_gateway_integration_response" "beneficiaries_integration_mock_200" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.beneficiaries.id
  http_method = aws_api_gateway_method.beneficiaries_gateway_method_mock.http_method
  status_code = aws_api_gateway_method_response.beneficiaries_200_mock.status_code
  response_templates = {
    "application/json" = <<EOT
{
  "message": "Beneficiaries fetched successfully",
  "responseCode": "200",
  "beneficiarylist": [
    {
      "userId": "mockUser1",
      "accountNumber": 1111111,
      "bankName": "Mock Bank A",
      "beneficiaryName": "Alice"
    },
    {
      "userId": "mockUser2",
      "accountNumber": 2222222,
      "bankName": "Mock Bank B",
      "beneficiaryName": "Bob"
    }
  ]
}
EOT
  }
}

####################
# POST /initiatetransfer
####################
resource "aws_api_gateway_method" "initiate_transfer_post_mock" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.initiate_transfer.id
http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "initiate_transfer_mock" {
    rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.initiate_transfer.id
http_method   = "POST"
  type                    = "MOCK"
  request_templates = {
    "application/json" = <<EOT
{
  "statusCode": 200
}
EOT
  }
}

resource "aws_api_gateway_method_response" "initiate_transfer_200_mock" {
    rest_api_id   =aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.initiate_transfer.id
http_method   = "POST"
  status_code = "200"
  response_models = {
    "application/json" = aws_api_gateway_model.transaction_response_model.name

  }
}

resource "aws_api_gateway_integration_response" "initiate_transfer_i_response_mock_200" {
    rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.initiate_transfer.id
http_method   = "POST"
  status_code = aws_api_gateway_method_response.initiate_transfer_200_mock.status_code
  response_templates = {
    "application/json" = <<EOT
{
  "message": "Transaction completed successfully",
  "responseCode": "200",
  "transaction": {
    "transactionId": "txn-12345",
    "amount": 500.0,
    "senderAccount": 123456,
    "receiverAccount": 654321
  }
}
EOT
  }
}

####################
# Deployment & Stage
####################
resource "aws_api_gateway_deployment" "deployment_mock" {
  depends_on = [
    aws_api_gateway_integration.add_beneficiary_mock,
    aws_api_gateway_integration.beneficiaries_integration_mock,
    aws_api_gateway_integration.initiate_transfer_mock
  ]
  rest_api_id = aws_api_gateway_rest_api.api.id
  description = "mock deployment"
}

resource "aws_api_gateway_stage" "mock" {
  rest_api_id   =  aws_api_gateway_rest_api.api.id
  deployment_id = aws_api_gateway_deployment.deployment_mock.id
  stage_name    = "mock"
}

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